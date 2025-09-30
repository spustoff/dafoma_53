//
//  SettingsView.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var settingsViewModel = SettingsViewModel()
    @StateObject private var taskViewModel = TaskViewModel()
    @State private var showingDeleteConfirmation = false
    @State private var showingExportSheet = false
    @State private var exportedData = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // App Info
                        appInfoSection
                        
                        // Notifications
                        notificationsSection
                        
                        // Goals
                        goalsSection
                        
                        // Preferences
                        preferencesSection
                        
                        // Data Management
                        dataManagementSection
                        
                        // Statistics
                        statisticsSection
                        
                        // Danger Zone
                        dangerZoneSection
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingExportSheet) {
            ExportDataView(exportedData: exportedData)
        }
        .alert("Delete Account", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                settingsViewModel.deleteAccount()
                taskViewModel.resetAllData()
            }
        } message: {
            Text("This will permanently delete all your data and reset the app. This action cannot be undone.")
        }
    }
    
    private var appInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("App Information")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                SettingsRow(
                    title: "Version",
                    value: settingsViewModel.appVersion,
                    showChevron: false
                )
                
                SettingsRow(
                    title: "Build",
                    value: settingsViewModel.buildNumber,
                    showChevron: false
                )
                
                SettingsRow(
                    title: "Storage Used",
                    value: settingsViewModel.getStorageUsage(),
                    showChevron: false
                )
            }
        }
    }
    
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Notifications")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Enable Notifications")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Toggle("", isOn: $settingsViewModel.notificationsEnabled)
                        .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#06dbab")))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                if settingsViewModel.notificationsEnabled {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Daily Reminder Time")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)
                        
                        DatePicker("Daily Reminder", selection: $settingsViewModel.dailyReminderTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(WheelDatePickerStyle())
                            .labelsHidden()
                            .accentColor(Color(hex: "#06dbab"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.gray.opacity(0.05))
                            .cornerRadius(12)
                    }
                }
            }
        }
    }
    
    private var goalsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Goals")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Weekly Goal
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Weekly Task Goal")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(settingsViewModel.weeklyGoal)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                    
                    Slider(value: Binding(
                        get: { Double(settingsViewModel.weeklyGoal) },
                        set: { settingsViewModel.weeklyGoal = Int($0) }
                    ), in: 1...50, step: 1)
                    .accentColor(Color(hex: "#06dbab"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                // Monthly Reading Goal
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Monthly Reading Goal")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(settingsViewModel.monthlyReadingGoal)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                    
                    Slider(value: Binding(
                        get: { Double(settingsViewModel.monthlyReadingGoal) },
                        set: { settingsViewModel.monthlyReadingGoal = Int($0) }
                    ), in: 1...20, step: 1)
                    .accentColor(Color(hex: "#06dbab"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                // Yearly Reading Goal
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Yearly Reading Goal")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(settingsViewModel.yearlyReadingGoal)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                    
                    Slider(value: Binding(
                        get: { Double(settingsViewModel.yearlyReadingGoal) },
                        set: { settingsViewModel.yearlyReadingGoal = Int($0) }
                    ), in: 1...100, step: 1)
                    .accentColor(Color(hex: "#06dbab"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
            }
        }
    }
    
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Preferences")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Default Priority
                HStack {
                    Text("Default Task Priority")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Menu {
                        ForEach(Task.TaskPriority.allCases, id: \.self) { priority in
                            Button(priority.rawValue) {
                                settingsViewModel.defaultTaskPriority = priority
                            }
                        }
                    } label: {
                        HStack {
                            Circle()
                                .fill(Color(hex: settingsViewModel.defaultTaskPriority.color))
                                .frame(width: 12, height: 12)
                            
                            Text(settingsViewModel.defaultTaskPriority.rawValue)
                                .foregroundColor(Color(hex: "#06dbab"))
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                                .font(.system(size: 12))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                // Default Category
                HStack {
                    Text("Default Task Category")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Menu {
                        ForEach(Task.TaskCategory.allCases, id: \.self) { category in
                            Button(category.rawValue) {
                                settingsViewModel.defaultTaskCategory = category
                            }
                        }
                    } label: {
                        HStack {
                            Text(settingsViewModel.defaultTaskCategory.rawValue)
                                .foregroundColor(Color(hex: "#06dbab"))
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                                .font(.system(size: 12))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                // Auto-delete completed tasks
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Auto-delete Completed Tasks")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        if settingsViewModel.autoDeleteCompletedTasks {
                            Text("After \(settingsViewModel.autoDeleteAfterDays) days")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $settingsViewModel.autoDeleteCompletedTasks)
                        .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#06dbab")))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                // Other preferences
                SettingsToggleRow(
                    title: "Show Task Badges",
                    isOn: $settingsViewModel.showTaskBadges
                )
                
                SettingsToggleRow(
                    title: "Enable Haptic Feedback",
                    isOn: $settingsViewModel.enableHapticFeedback
                )
                
                SettingsToggleRow(
                    title: "Enable Sound Effects",
                    isOn: $settingsViewModel.enableSoundEffects
                )
            }
        }
    }
    
    private var dataManagementSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Data Management")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Export format
                HStack {
                    Text("Export Format")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Menu {
                        ForEach(SettingsViewModel.ExportFormat.allCases, id: \.self) { format in
                            Button(format.rawValue) {
                                settingsViewModel.dataExportFormat = format
                            }
                        }
                    } label: {
                        HStack {
                            Text(settingsViewModel.dataExportFormat.rawValue)
                                .foregroundColor(Color(hex: "#06dbab"))
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                                .font(.system(size: 12))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                // Export data button
                Button("Export Data") {
                    if let data = settingsViewModel.exportData() {
                        exportedData = data
                        showingExportSheet = true
                    }
                }
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(hex: "#06dbab"))
                .cornerRadius(12)
            }
        }
    }
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                StatisticRow(
                    title: "Total Tasks",
                    value: "\(taskViewModel.statistics.totalTasks)"
                )
                
                StatisticRow(
                    title: "Completion Rate",
                    value: "\(Int(taskViewModel.statistics.completionRate))%"
                )
                
                StatisticRow(
                    title: "Tasks This Week",
                    value: "\(taskViewModel.statistics.tasksCompletedThisWeek)"
                )
                
                StatisticRow(
                    title: "Books Read",
                    value: "\(taskViewModel.readingStatistics.completedBooks)"
                )
                
                StatisticRow(
                    title: "Pages Read",
                    value: "\(taskViewModel.readingStatistics.totalPagesRead)"
                )
                
                if !taskViewModel.statistics.mostProductiveDay.isEmpty {
                    StatisticRow(
                        title: "Most Productive Day",
                        value: taskViewModel.statistics.mostProductiveDay
                    )
                }
            }
        }
    }
    
    private var dangerZoneSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Danger Zone")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "#ff2300"))
            
            VStack(spacing: 12) {
                Button("Reset Settings") {
                    settingsViewModel.resetSettings()
                }
                .foregroundColor(Color(hex: "#ff2300"))
                .font(.system(size: 16, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(hex: "#ff2300").opacity(0.1))
                .cornerRadius(12)
                
                Button("Delete Account") {
                    showingDeleteConfirmation = true
                }
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(hex: "#ff2300"))
                .cornerRadius(12)
            }
        }
    }
}

struct SettingsRow: View {
    let title: String
    let value: String
    let showChevron: Bool
    
    init(title: String, value: String, showChevron: Bool = true) {
        self.title = title
        self.value = value
        self.showChevron = showChevron
    }
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16))
                .foregroundColor(.gray)
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct SettingsToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#06dbab")))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct StatisticRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#06dbab"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct ExportDataView: View {
    let exportedData: String
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                ScrollView {
                    Text(exportedData)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.white)
                        .padding()
                }
            }
            .navigationTitle("Exported Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color(hex: "#06dbab"))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Share") {
                        let activityVC = UIActivityViewController(
                            activityItems: [exportedData],
                            applicationActivities: nil
                        )
                        
                        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let window = windowScene.windows.first {
                            window.rootViewController?.present(activityVC, animated: true)
                        }
                    }
                    .foregroundColor(Color(hex: "#06dbab"))
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
