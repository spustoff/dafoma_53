//
//  TaskModel.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

struct Task: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var isCompleted: Bool = false
    var priority: TaskPriority = .medium
    var category: TaskCategory = .personal
    var dueDate: Date?
    var createdDate: Date = Date()
    var completedDate: Date?
    var isAutomated: Bool = false
    var automationTrigger: AutomationTrigger?
    var tags: [String] = []
    var bookReference: BookReference?
    
    enum TaskPriority: String, CaseIterable, Codable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        case urgent = "Urgent"
        
        var color: String {
            switch self {
            case .low: return "#06dbab"
            case .medium: return "#06dbab"
            case .high: return "#ff2300"
            case .urgent: return "#ff2300"
            }
        }
    }
    
    enum TaskCategory: String, CaseIterable, Codable {
        case personal = "Personal"
        case work = "Work"
        case reading = "Reading"
        case health = "Health"
        case learning = "Learning"
        case other = "Other"
    }
    
    struct AutomationTrigger: Codable {
        var type: TriggerType
        var timeInterval: TimeInterval?
        var specificTime: Date?
        var location: String?
        
        enum TriggerType: String, CaseIterable, Codable {
            case time = "Time-based"
            case location = "Location-based"
            case completion = "On completion"
            case daily = "Daily"
            case weekly = "Weekly"
        }
    }
    
    struct BookReference: Codable {
        var bookTitle: String
        var author: String
        var chapter: String?
        var pageNumber: Int?
        var notes: String?
    }
}

// MARK: - Task Statistics
struct TaskStatistics: Codable {
    var totalTasks: Int = 0
    var completedTasks: Int = 0
    var pendingTasks: Int = 0
    var completionRate: Double {
        guard totalTasks > 0 else { return 0.0 }
        return Double(completedTasks) / Double(totalTasks) * 100
    }
    var tasksCompletedToday: Int = 0
    var tasksCompletedThisWeek: Int = 0
    var tasksCompletedThisMonth: Int = 0
    var averageCompletionTime: TimeInterval = 0
    var mostProductiveDay: String = ""
    var categoryBreakdown: [String: Int] = [:]
}
