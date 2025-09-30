//
//  TaskViewModel.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import Combine

class TaskViewModel: ObservableObject {
    @Published var tasks: [Task] = []
    @Published var books: [Book] = []
    @Published var statistics: TaskStatistics = TaskStatistics()
    @Published var readingStatistics: ReadingStatistics = ReadingStatistics()
    @Published var isLoading = false
    @Published var searchText = ""
    @Published var selectedCategory: Task.TaskCategory?
    @Published var selectedPriority: Task.TaskPriority?
    @Published var showCompletedTasks = true
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadTasks()
        loadBooks()
        updateStatistics()
        setupSearchAndFiltering()
    }
    
    // MARK: - Computed Properties
    var filteredTasks: [Task] {
        var filtered = tasks
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.description.localizedCaseInsensitiveContains(searchText) ||
                task.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by priority
        if let priority = selectedPriority {
            filtered = filtered.filter { $0.priority == priority }
        }
        
        // Filter by completion status
        if !showCompletedTasks {
            filtered = filtered.filter { !$0.isCompleted }
        }
        
        return filtered.sorted { task1, task2 in
            // Sort by priority first, then by due date
            if task1.priority != task2.priority {
                return task1.priority.rawValue > task2.priority.rawValue
            }
            
            if let date1 = task1.dueDate, let date2 = task2.dueDate {
                return date1 < date2
            }
            
            if task1.dueDate != nil && task2.dueDate == nil {
                return true
            }
            
            if task1.dueDate == nil && task2.dueDate != nil {
                return false
            }
            
            return task1.createdDate > task2.createdDate
        }
    }
    
    var todayTasks: [Task] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate >= today && dueDate < tomorrow
        }
    }
    
    var overdueTasks: [Task] {
        let today = Calendar.current.startOfDay(for: Date())
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate < today && !task.isCompleted
        }
    }
    
    var upcomingTasks: [Task] {
        let today = Calendar.current.startOfDay(for: Date())
        let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: today)!
        
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate > today && dueDate <= nextWeek && !task.isCompleted
        }
    }
    
    // MARK: - Task Management
    func addTask(_ task: Task) {
        tasks.append(task)
        saveTasks()
        updateStatistics()
        
        // Schedule notification if due date is set
        if task.dueDate != nil {
            NotificationService.shared.scheduleTaskReminder(for: task)
        }
        
        // Add to automation service if automated
        if task.isAutomated {
            TaskAutomationService.shared.addAutomatedTask(task)
        }
    }
    
    func updateTask(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            let oldTask = tasks[index]
            tasks[index] = task
            saveTasks()
            updateStatistics()
            
            // Update notifications
            NotificationService.shared.cancelNotification(with: "task-\(task.id.uuidString)")
            if task.dueDate != nil {
                NotificationService.shared.scheduleTaskReminder(for: task)
            }
            
            // Update automation
            if oldTask.isAutomated && !task.isAutomated {
                TaskAutomationService.shared.removeAutomatedTask(task)
            } else if task.isAutomated {
                TaskAutomationService.shared.updateAutomatedTask(task)
            }
        }
    }
    
    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
        updateStatistics()
        
        // Cancel notifications
        NotificationService.shared.cancelNotification(with: "task-\(task.id.uuidString)")
        
        // Remove from automation
        if task.isAutomated {
            TaskAutomationService.shared.removeAutomatedTask(task)
        }
    }
    
    func toggleTaskCompletion(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            tasks[index].completedDate = tasks[index].isCompleted ? Date() : nil
            saveTasks()
            updateStatistics()
        }
    }
    
    func duplicateTask(_ task: Task) {
        var newTask = task
        newTask.title = "\(task.title) (Copy)"
        newTask.isCompleted = false
        newTask.completedDate = nil
        newTask.createdDate = Date()
        addTask(newTask)
    }
    
    // MARK: - Book Management
    func addBook(_ book: Book) {
        books.append(book)
        saveBooks()
        updateReadingStatistics()
    }
    
    func updateBook(_ book: Book) {
        if let index = books.firstIndex(where: { $0.id == book.id }) {
            books[index] = book
            saveBooks()
            updateReadingStatistics()
        }
    }
    
    func deleteBook(_ book: Book) {
        books.removeAll { $0.id == book.id }
        saveBooks()
        updateReadingStatistics()
    }
    
    func addReadingSession(to book: Book, session: ReadingSession) {
        if let index = books.firstIndex(where: { $0.id == book.id }) {
            books[index].readingSessions.append(session)
            books[index].currentPage += session.pagesRead
            
            if books[index].currentPage >= books[index].totalPages {
                books[index].isCompleted = true
                books[index].completedDate = Date()
            }
            
            saveBooks()
            updateReadingStatistics()
        }
    }
    
    func extractTasksFromBook(_ book: Book, insights: [String]) {
        for insight in insights {
            let task = Task(
                title: "Reading Task: \(insight)",
                description: "Task extracted from \(book.title)",
                category: .reading,
                bookReference: Task.BookReference(
                    bookTitle: book.title,
                    author: book.author,
                    notes: insight
                )
            )
            addTask(task)
            
            // Link task to book
            if let index = books.firstIndex(where: { $0.id == book.id }) {
                books[index].extractedTasks.append(task.id.uuidString)
                saveBooks()
            }
        }
    }
    
    // MARK: - Statistics
    private func updateStatistics() {
        statistics.totalTasks = tasks.count
        statistics.completedTasks = tasks.filter { $0.isCompleted }.count
        statistics.pendingTasks = tasks.filter { !$0.isCompleted }.count
        
        // Tasks completed today
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        statistics.tasksCompletedToday = tasks.filter { task in
            guard let completedDate = task.completedDate else { return false }
            return completedDate >= today && completedDate < tomorrow
        }.count
        
        // Tasks completed this week
        let weekStart = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        statistics.tasksCompletedThisWeek = tasks.filter { task in
            guard let completedDate = task.completedDate else { return false }
            return completedDate >= weekStart
        }.count
        
        // Tasks completed this month
        let monthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
        statistics.tasksCompletedThisMonth = tasks.filter { task in
            guard let completedDate = task.completedDate else { return false }
            return completedDate >= monthStart
        }.count
        
        // Category breakdown
        statistics.categoryBreakdown = Dictionary(grouping: tasks, by: { $0.category.rawValue })
            .mapValues { $0.count }
        
        // Most productive day
        let completedTasks = tasks.filter { $0.isCompleted && $0.completedDate != nil }
        let dayGroups = Dictionary(grouping: completedTasks) { task in
            Calendar.current.component(.weekday, from: task.completedDate!)
        }
        
        if let mostProductiveDay = dayGroups.max(by: { $0.value.count < $1.value.count }) {
            let dayFormatter = DateFormatter()
            dayFormatter.dateFormat = "EEEE"
            let date = Calendar.current.date(from: DateComponents(weekday: mostProductiveDay.key))!
            statistics.mostProductiveDay = dayFormatter.string(from: date)
        }
    }
    
    private func updateReadingStatistics() {
        readingStatistics.totalBooks = books.count
        readingStatistics.completedBooks = books.filter { $0.isCompleted }.count
        readingStatistics.currentlyReading = books.filter { !$0.isCompleted && $0.currentPage > 0 }.count
        readingStatistics.totalPagesRead = books.reduce(0) { $0 + $1.currentPage }
        
        let completedBooks = books.filter { $0.isCompleted && $0.rating > 0 }
        if !completedBooks.isEmpty {
            readingStatistics.averageRating = Double(completedBooks.reduce(0) { $0 + $1.rating }) / Double(completedBooks.count)
        }
        
        readingStatistics.totalReadingTime = books.flatMap { $0.readingSessions }.reduce(0) { $0 + $1.duration }
        
        // Books read this year
        let yearStart = Calendar.current.dateInterval(of: .year, for: Date())?.start ?? Date()
        readingStatistics.booksReadThisYear = books.filter { book in
            guard let completedDate = book.completedDate else { return false }
            return completedDate >= yearStart
        }.count
        
        // Books read this month
        let monthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
        readingStatistics.booksReadThisMonth = books.filter { book in
            guard let completedDate = book.completedDate else { return false }
            return completedDate >= monthStart
        }.count
        
        // Genre breakdown
        readingStatistics.genreBreakdown = Dictionary(grouping: books, by: { $0.genre.rawValue })
            .mapValues { $0.count }
        
        // Favorite genre
        if let favoriteGenre = readingStatistics.genreBreakdown.max(by: { $0.value < $1.value }) {
            readingStatistics.favoriteGenre = favoriteGenre.key
        }
    }
    
    // MARK: - Search and Filtering
    private func setupSearchAndFiltering() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { _ in
                // Trigger UI update through filteredTasks computed property
            }
            .store(in: &cancellables)
    }
    
    func clearFilters() {
        searchText = ""
        selectedCategory = nil
        selectedPriority = nil
        showCompletedTasks = true
    }
    
    // MARK: - Persistence
    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: "Tasks")
        }
    }
    
    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: "Tasks"),
           let decoded = try? JSONDecoder().decode([Task].self, from: data) {
            tasks = decoded
        }
    }
    
    private func saveBooks() {
        if let encoded = try? JSONEncoder().encode(books) {
            UserDefaults.standard.set(encoded, forKey: "Books")
        }
    }
    
    private func loadBooks() {
        if let data = UserDefaults.standard.data(forKey: "Books"),
           let decoded = try? JSONDecoder().decode([Book].self, from: data) {
            books = decoded
        }
    }
    
    // MARK: - Bulk Operations
    func deleteAllCompletedTasks() {
        tasks.removeAll { $0.isCompleted }
        saveTasks()
        updateStatistics()
    }
    
    func markAllTasksAsCompleted() {
        for index in tasks.indices {
            if !tasks[index].isCompleted {
                tasks[index].isCompleted = true
                tasks[index].completedDate = Date()
            }
        }
        saveTasks()
        updateStatistics()
    }
    
    func resetAllData() {
        tasks.removeAll()
        books.removeAll()
        saveTasks()
        saveBooks()
        updateStatistics()
        updateReadingStatistics()
        
        // Cancel all notifications
        NotificationService.shared.cancelAllNotifications()
    }
}
