//
//  NotificationService.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import UserNotifications

class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    private init() {}
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    print("Notification permission granted")
                } else {
                    print("Notification permission denied")
                }
            }
        }
    }
    
    func scheduleTaskReminder(for task: Task) {
        guard let dueDate = task.dueDate else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = task.title
        content.sound = .default
        content.badge = 1
        
        // Schedule notification 1 hour before due date
        let reminderDate = dueDate.addingTimeInterval(-3600)
        
        if reminderDate > Date() {
            let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            
            let request = UNNotificationRequest(
                identifier: "task-\(task.id.uuidString)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error)")
                }
            }
        }
    }
    
    func scheduleAutomatedTaskNotification(for task: Task) {
        guard let trigger = task.automationTrigger else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Automated Task"
        content.body = "Time to complete: \(task.title)"
        content.sound = .default
        content.badge = 1
        
        var notificationTrigger: UNNotificationTrigger?
        
        switch trigger.type {
        case .daily:
            if let specificTime = trigger.specificTime {
                let dateComponents = Calendar.current.dateComponents([.hour, .minute], from: specificTime)
                notificationTrigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            }
        case .weekly:
            if let specificTime = trigger.specificTime {
                let dateComponents = Calendar.current.dateComponents([.weekday, .hour, .minute], from: specificTime)
                notificationTrigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            }
        case .time:
            if let timeInterval = trigger.timeInterval {
                notificationTrigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
            }
        default:
            break
        }
        
        if let trigger = notificationTrigger {
            let request = UNNotificationRequest(
                identifier: "automated-task-\(task.id.uuidString)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling automated notification: \(error)")
                }
            }
        }
    }
    
    func scheduleReadingReminder(for book: Book, at time: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Reading Time"
        content.body = "Continue reading \(book.title)"
        content.sound = .default
        content.badge = 1
        
        let dateComponents = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "reading-\(book.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling reading reminder: \(error)")
            }
        }
    }
    
    func cancelNotification(with identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests)
            }
        }
    }
}
