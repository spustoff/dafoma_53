//
//  BookModel.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

struct Book: Identifiable, Codable {
    let id = UUID()
    var title: String
    var author: String
    var isbn: String?
    var genre: BookGenre = .other
    var totalPages: Int = 0
    var currentPage: Int = 0
    var isCompleted: Bool = false
    var startDate: Date?
    var completedDate: Date?
    var rating: Int = 0 // 1-5 stars
    var notes: String = ""
    var readingSessions: [ReadingSession] = []
    var extractedTasks: [String] = [] // Task IDs extracted from this book
    
    enum BookGenre: String, CaseIterable, Codable {
        case fiction = "Fiction"
        case nonFiction = "Non-Fiction"
        case biography = "Biography"
        case selfHelp = "Self-Help"
        case business = "Business"
        case science = "Science"
        case history = "History"
        case philosophy = "Philosophy"
        case psychology = "Psychology"
        case technology = "Technology"
        case other = "Other"
    }
    
    var progress: Double {
        guard totalPages > 0 else { return 0.0 }
        return Double(currentPage) / Double(totalPages) * 100
    }
    
    var estimatedTimeToComplete: TimeInterval {
        guard totalPages > 0, currentPage > 0 else { return 0 }
        let averageReadingSpeed = calculateAverageReadingSpeed()
        let remainingPages = totalPages - currentPage
        return TimeInterval(remainingPages) * averageReadingSpeed
    }
    
    private func calculateAverageReadingSpeed() -> TimeInterval {
        guard !readingSessions.isEmpty else { return 120 } // Default 2 minutes per page
        
        let totalTime = readingSessions.reduce(0) { $0 + $1.duration }
        let totalPagesRead = readingSessions.reduce(0) { $0 + $1.pagesRead }
        
        guard totalPagesRead > 0 else { return 120 }
        return totalTime / TimeInterval(totalPagesRead)
    }
}

struct ReadingSession: Identifiable, Codable {
    let id = UUID()
    var startTime: Date
    var endTime: Date
    var pagesRead: Int
    var notes: String = ""
    var extractedInsights: [String] = []
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
}

// MARK: - Reading Statistics
struct ReadingStatistics: Codable {
    var totalBooks: Int = 0
    var completedBooks: Int = 0
    var currentlyReading: Int = 0
    var totalPagesRead: Int = 0
    var averageRating: Double = 0.0
    var totalReadingTime: TimeInterval = 0
    var booksReadThisYear: Int = 0
    var booksReadThisMonth: Int = 0
    var favoriteGenre: String = ""
    var readingStreak: Int = 0 // Days
    var genreBreakdown: [String: Int] = [:]
    var monthlyReadingGoal: Int = 2
    var yearlyReadingGoal: Int = 24
}
