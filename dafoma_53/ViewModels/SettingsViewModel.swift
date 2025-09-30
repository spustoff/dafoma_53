//
//  SettingsViewModel.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import Combine
import UserNotifications

class SettingsViewModel: ObservableObject {
    @Published var notificationsEnabled = true
    @Published var dailyReminderTime = Date()
    @Published var weeklyGoal = 5
    @Published var monthlyReadingGoal = 2
    @Published var yearlyReadingGoal = 24
    @Published var appTheme: AppTheme = .dark
    @Published var defaultTaskPriority: Task.TaskPriority = .medium
    @Published var defaultTaskCategory: Task.TaskCategory = .personal
    @Published var autoDeleteCompletedTasks = false
    @Published var autoDeleteAfterDays = 30
    @Published var showTaskBadges = true
    @Published var enableHapticFeedback = true
    @Published var enableSoundEffects = true
    @Published var dataExportFormat: ExportFormat = .json
    
    private var cancellables = Set<AnyCancellable>()
    
    enum AppTheme: String, CaseIterable {
        case dark = "Dark"
        case light = "Light"
        case system = "System"
    }
    
    enum ExportFormat: String, CaseIterable {
        case json = "JSON"
        case csv = "CSV"
    }
    
    init() {
        loadSettings()
        setupSettingsObservers()
    }
    
    // MARK: - Settings Management
    func saveSettings() {
        UserDefaults.standard.set(notificationsEnabled, forKey: "NotificationsEnabled")
        UserDefaults.standard.set(dailyReminderTime, forKey: "DailyReminderTime")
        UserDefaults.standard.set(weeklyGoal, forKey: "WeeklyGoal")
        UserDefaults.standard.set(monthlyReadingGoal, forKey: "MonthlyReadingGoal")
        UserDefaults.standard.set(yearlyReadingGoal, forKey: "YearlyReadingGoal")
        UserDefaults.standard.set(appTheme.rawValue, forKey: "AppTheme")
        UserDefaults.standard.set(defaultTaskPriority.rawValue, forKey: "DefaultTaskPriority")
        UserDefaults.standard.set(defaultTaskCategory.rawValue, forKey: "DefaultTaskCategory")
        UserDefaults.standard.set(autoDeleteCompletedTasks, forKey: "AutoDeleteCompletedTasks")
        UserDefaults.standard.set(autoDeleteAfterDays, forKey: "AutoDeleteAfterDays")
        UserDefaults.standard.set(showTaskBadges, forKey: "ShowTaskBadges")
        UserDefaults.standard.set(enableHapticFeedback, forKey: "EnableHapticFeedback")
        UserDefaults.standard.set(enableSoundEffects, forKey: "EnableSoundEffects")
        UserDefaults.standard.set(dataExportFormat.rawValue, forKey: "DataExportFormat")
    }
    
    private func loadSettings() {
        notificationsEnabled = UserDefaults.standard.bool(forKey: "NotificationsEnabled")
        
        if let timeData = UserDefaults.standard.object(forKey: "DailyReminderTime") as? Date {
            dailyReminderTime = timeData
        } else {
            // Default to 9:00 AM
            let calendar = Calendar.current
            dailyReminderTime = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
        }
        
        weeklyGoal = UserDefaults.standard.integer(forKey: "WeeklyGoal")
        if weeklyGoal == 0 { weeklyGoal = 5 }
        
        monthlyReadingGoal = UserDefaults.standard.integer(forKey: "MonthlyReadingGoal")
        if monthlyReadingGoal == 0 { monthlyReadingGoal = 2 }
        
        yearlyReadingGoal = UserDefaults.standard.integer(forKey: "YearlyReadingGoal")
        if yearlyReadingGoal == 0 { yearlyReadingGoal = 24 }
        
        if let themeString = UserDefaults.standard.string(forKey: "AppTheme"),
           let theme = AppTheme(rawValue: themeString) {
            appTheme = theme
        }
        
        if let priorityString = UserDefaults.standard.string(forKey: "DefaultTaskPriority"),
           let priority = Task.TaskPriority(rawValue: priorityString) {
            defaultTaskPriority = priority
        }
        
        if let categoryString = UserDefaults.standard.string(forKey: "DefaultTaskCategory"),
           let category = Task.TaskCategory(rawValue: categoryString) {
            defaultTaskCategory = category
        }
        
        autoDeleteCompletedTasks = UserDefaults.standard.bool(forKey: "AutoDeleteCompletedTasks")
        
        autoDeleteAfterDays = UserDefaults.standard.integer(forKey: "AutoDeleteAfterDays")
        if autoDeleteAfterDays == 0 { autoDeleteAfterDays = 30 }
        
        showTaskBadges = UserDefaults.standard.bool(forKey: "ShowTaskBadges")
        enableHapticFeedback = UserDefaults.standard.bool(forKey: "EnableHapticFeedback")
        enableSoundEffects = UserDefaults.standard.bool(forKey: "EnableSoundEffects")
        
        if let formatString = UserDefaults.standard.string(forKey: "DataExportFormat"),
           let format = ExportFormat(rawValue: formatString) {
            dataExportFormat = format
        }
    }
    
    private func setupSettingsObservers() {
        // Save settings whenever they change
        Publishers.CombineLatest4(
            $notificationsEnabled,
            $dailyReminderTime,
            $weeklyGoal,
            $monthlyReadingGoal
        )
        .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
        .sink { [weak self] _, _, _, _ in
            self?.saveSettings()
        }
        .store(in: &cancellables)
        
        Publishers.CombineLatest4(
            $yearlyReadingGoal,
            $appTheme,
            $defaultTaskPriority,
            $defaultTaskCategory
        )
        .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
        .sink { [weak self] _, _, _, _ in
            self?.saveSettings()
        }
        .store(in: &cancellables)
        
        Publishers.CombineLatest4(
            $autoDeleteCompletedTasks,
            $autoDeleteAfterDays,
            $showTaskBadges,
            $enableHapticFeedback
        )
        .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
        .sink { [weak self] _, _, _, _ in
            self?.saveSettings()
        }
        .store(in: &cancellables)
        
        Publishers.CombineLatest3(
            $enableSoundEffects,
            $dataExportFormat,
            $notificationsEnabled
        )
        .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
        .sink { [weak self] _, _, notificationsEnabled in
            self?.saveSettings()
            
            // Request notification permission if enabled
            if notificationsEnabled {
                NotificationService.shared.requestPermission()
            }
        }
        .store(in: &cancellables)
    }
    
    // MARK: - Data Management
    func exportData() -> String? {
        let tasks = UserDefaults.standard.data(forKey: "Tasks")
        let books = UserDefaults.standard.data(forKey: "Books")
        
        switch dataExportFormat {
        case .json:
            return exportAsJSON(tasks: tasks, books: books)
        case .csv:
            return exportAsCSV(tasks: tasks, books: books)
        }
    }
    
    private func exportAsJSON(tasks: Data?, books: Data?) -> String? {
        var exportData: [String: Any] = [:]
        exportData["exportDate"] = ISO8601DateFormatter().string(from: Date())
        exportData["version"] = "1.0"
        
        if let tasksData = tasks,
           let tasksArray = try? JSONSerialization.jsonObject(with: tasksData) {
            exportData["tasks"] = tasksArray
        }
        
        if let booksData = books,
           let booksArray = try? JSONSerialization.jsonObject(with: booksData) {
            exportData["books"] = booksArray
        }
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted) {
            return String(data: jsonData, encoding: .utf8)
        }
        
        return nil
    }
    
    private func exportAsCSV(tasks: Data?, books: Data?) -> String? {
        var csvContent = "Type,Title,Description,Status,Created Date,Completed Date\n"
        
        if let tasksData = tasks,
           let tasksArray = try? JSONDecoder().decode([Task].self, from: tasksData) {
            for task in tasksArray {
                let row = "\"\(task.title)\",\"\(task.description)\",\"\(task.isCompleted ? "Completed" : "Pending")\",\"\(task.createdDate)\",\"\(task.completedDate?.description ?? "")\"\n"
                csvContent += "Task," + row
            }
        }
        
        if let booksData = books,
           let booksArray = try? JSONDecoder().decode([Book].self, from: booksData) {
            for book in booksArray {
                let row = "\"\(book.title)\",\"\(book.author)\",\"\(book.isCompleted ? "Completed" : "Reading")\",\"\(book.startDate?.description ?? "")\",\"\(book.completedDate?.description ?? "")\"\n"
                csvContent += "Book," + row
            }
        }
        
        return csvContent
    }
    
    func importData(from jsonString: String) -> Bool {
        guard let data = jsonString.data(using: .utf8),
              let importData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return false
        }
        
        if let tasksArray = importData["tasks"] as? [[String: Any]],
           let tasksData = try? JSONSerialization.data(withJSONObject: tasksArray) {
            UserDefaults.standard.set(tasksData, forKey: "Tasks")
        }
        
        if let booksArray = importData["books"] as? [[String: Any]],
           let booksData = try? JSONSerialization.data(withJSONObject: booksArray) {
            UserDefaults.standard.set(booksData, forKey: "Books")
        }
        
        return true
    }
    
    func deleteAccount() {
        // Clear all user data
        let defaults = UserDefaults.standard
        let dictionary = defaults.dictionaryRepresentation()
        
        dictionary.keys.forEach { key in
            defaults.removeObject(forKey: key)
        }
        
        // Cancel all notifications
        NotificationService.shared.cancelAllNotifications()
        
        // Reset to default settings
        loadSettings()
        
        print("Account deleted and app reset to default state")
    }
    
    func resetSettings() {
        let defaults = UserDefaults.standard
        
        // Remove only settings keys, keep user data
        let settingsKeys = [
            "NotificationsEnabled", "DailyReminderTime", "WeeklyGoal",
            "MonthlyReadingGoal", "YearlyReadingGoal", "AppTheme",
            "DefaultTaskPriority", "DefaultTaskCategory", "AutoDeleteCompletedTasks",
            "AutoDeleteAfterDays", "ShowTaskBadges", "EnableHapticFeedback",
            "EnableSoundEffects", "DataExportFormat"
        ]
        
        settingsKeys.forEach { defaults.removeObject(forKey: $0) }
        
        // Reload default settings
        loadSettings()
    }
    
    // MARK: - Computed Properties
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    var appName: String {
        Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String ?? "TaskMasterPin"
    }
    
    // MARK: - Notification Management
    func scheduleDailyReminder() {
        guard notificationsEnabled else { return }
        
        // Cancel existing daily reminder
        NotificationService.shared.cancelNotification(with: "daily-reminder")
        
        // Schedule new daily reminder
        let content = UNMutableNotificationContent()
        content.title = "Daily Task Reminder"
        content.body = "Don't forget to check your tasks for today!"
        content.sound = .default
        
        let dateComponents = Calendar.current.dateComponents([.hour, .minute], from: dailyReminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily-reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling daily reminder: \(error)")
            }
        }
    }
    
    // MARK: - Helper Methods
    func getStorageUsage() -> String {
        let tasksData = UserDefaults.standard.data(forKey: "Tasks")
        let booksData = UserDefaults.standard.data(forKey: "Books")
        
        let tasksSize = tasksData?.count ?? 0
        let booksSize = booksData?.count ?? 0
        let totalSize = tasksSize + booksSize
        
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        
        return formatter.string(fromByteCount: Int64(totalSize))
    }
}
