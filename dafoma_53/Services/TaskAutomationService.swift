//
//  TaskAutomationService.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import Combine
import UIKit

class TaskAutomationService: ObservableObject {
    static let shared = TaskAutomationService()
    
    @Published var automatedTasks: [Task] = []
    private var cancellables = Set<AnyCancellable>()
    private var automationTimers: [UUID: Timer] = [:]
    
    private init() {
        loadAutomatedTasks()
        setupAutomationMonitoring()
    }
    
    func addAutomatedTask(_ task: Task) {
        guard task.isAutomated, let trigger = task.automationTrigger else { return }
        
        automatedTasks.append(task)
        saveAutomatedTasks()
        scheduleAutomation(for: task, with: trigger)
    }
    
    func removeAutomatedTask(_ task: Task) {
        automatedTasks.removeAll { $0.id == task.id }
        saveAutomatedTasks()
        cancelAutomation(for: task)
    }
    
    func updateAutomatedTask(_ task: Task) {
        if let index = automatedTasks.firstIndex(where: { $0.id == task.id }) {
            automatedTasks[index] = task
            saveAutomatedTasks()
            
            // Reschedule automation
            cancelAutomation(for: task)
            if let trigger = task.automationTrigger {
                scheduleAutomation(for: task, with: trigger)
            }
        }
    }
    
    private func scheduleAutomation(for task: Task, with trigger: Task.AutomationTrigger) {
        switch trigger.type {
        case .daily:
            scheduleDailyAutomation(for: task, trigger: trigger)
        case .weekly:
            scheduleWeeklyAutomation(for: task, trigger: trigger)
        case .time:
            scheduleTimeBasedAutomation(for: task, trigger: trigger)
        default:
            break
        }
    }
    
    private func scheduleDailyAutomation(for task: Task, trigger: Task.AutomationTrigger) {
        guard let specificTime = trigger.specificTime else { return }
        
        let calendar = Calendar.current
        let now = Date()
        
        var nextTriggerDate = calendar.date(bySettingHour: calendar.component(.hour, from: specificTime),
                                            minute: calendar.component(.minute, from: specificTime),
                                            second: 0,
                                            of: now) ?? now
        
        // If the time has passed today, schedule for tomorrow
        if nextTriggerDate <= now {
            nextTriggerDate = calendar.date(byAdding: .day, value: 1, to: nextTriggerDate) ?? now
        }
        
        let timeInterval = nextTriggerDate.timeIntervalSince(now)
        
        let timer = Timer.scheduledTimer(withTimeInterval: timeInterval, repeats: false) { [weak self] _ in
            self?.executeAutomatedTask(task)
            // Reschedule for next day
            self?.scheduleDailyAutomation(for: task, trigger: trigger)
        }
        
        automationTimers[task.id] = timer
    }
    
    private func scheduleWeeklyAutomation(for task: Task, trigger: Task.AutomationTrigger) {
        guard let specificTime = trigger.specificTime else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let weekday = calendar.component(.weekday, from: specificTime)
        
        var nextTriggerDate = calendar.nextDate(
            after: now,
            matching: DateComponents(
                hour: calendar.component(.hour, from: specificTime),
                minute: calendar.component(.minute, from: specificTime),
                weekday: weekday
            ),
            matchingPolicy: .nextTime
        ) ?? now
        
        let timeInterval = nextTriggerDate.timeIntervalSince(now)
        
        let timer = Timer.scheduledTimer(withTimeInterval: timeInterval, repeats: false) { [weak self] _ in
            self?.executeAutomatedTask(task)
            // Reschedule for next week
            self?.scheduleWeeklyAutomation(for: task, trigger: trigger)
        }
        
        automationTimers[task.id] = timer
    }
    
    private func scheduleTimeBasedAutomation(for task: Task, trigger: Task.AutomationTrigger) {
        guard let timeInterval = trigger.timeInterval else { return }
        
        let timer = Timer.scheduledTimer(withTimeInterval: timeInterval, repeats: false) { [weak self] _ in
            self?.executeAutomatedTask(task)
        }
        
        automationTimers[task.id] = timer
    }
    
    private func executeAutomatedTask(_ task: Task) {
        // Send notification
        NotificationService.shared.scheduleAutomatedTaskNotification(for: task)
        
        // Log automation execution
        print("Automated task executed: \(task.title)")
        
        // Post notification for UI updates
        NotificationCenter.default.post(
            name: NSNotification.Name("AutomatedTaskExecuted"),
            object: task
        )
    }
    
    private func cancelAutomation(for task: Task) {
        automationTimers[task.id]?.invalidate()
        automationTimers.removeValue(forKey: task.id)
    }
    
    private func setupAutomationMonitoring() {
        // Monitor for app lifecycle changes
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.restoreAutomations()
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
            .sink { [weak self] _ in
                self?.pauseAutomations()
            }
            .store(in: &cancellables)
    }
    
    private func restoreAutomations() {
        // Restore all automated tasks when app becomes active
        for task in automatedTasks {
            if let trigger = task.automationTrigger {
                scheduleAutomation(for: task, with: trigger)
            }
        }
    }
    
    private func pauseAutomations() {
        // Pause all timers when app goes to background
        for timer in automationTimers.values {
            timer.invalidate()
        }
        automationTimers.removeAll()
    }
    
    // MARK: - Persistence
    private func saveAutomatedTasks() {
        if let encoded = try? JSONEncoder().encode(automatedTasks) {
            UserDefaults.standard.set(encoded, forKey: "AutomatedTasks")
        }
    }
    
    private func loadAutomatedTasks() {
        if let data = UserDefaults.standard.data(forKey: "AutomatedTasks"),
           let decoded = try? JSONDecoder().decode([Task].self, from: data) {
            automatedTasks = decoded
        }
    }
    
    // MARK: - Helper Methods
    func getActiveAutomations() -> [Task] {
        return automatedTasks.filter { automationTimers[$0.id] != nil }
    }
    
    func getAutomationStatus(for task: Task) -> String {
        if automationTimers[task.id] != nil {
            return "Active"
        } else if automatedTasks.contains(where: { $0.id == task.id }) {
            return "Scheduled"
        } else {
            return "Inactive"
        }
    }
}
