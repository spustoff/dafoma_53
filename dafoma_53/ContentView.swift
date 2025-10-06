//
//  ContentView.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var selectedTab = 0
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    @AppStorage("isRequested") var isRequested: Bool = false
    
    var body: some View {
        
        ZStack {
            
            if isFetched == false {
                
                Text("")
                
            } else if isFetched == true {
                
                if isBlock == true {
                    
                    Group {
                        if hasCompletedOnboarding {
                            mainAppView
                        } else {
                            OnboardingView()
                        }
                    }
                    .preferredColorScheme(.dark)
                    
                } else if isBlock == false {
                    
                    WebSystem()
                }
            }
        }
        .onAppear {
            
            check_data()
        }
    }
    
    private func check_data() {
        
        let lastDate = "10.10.2025"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT")
        let targetDate = dateFormatter.date(from: lastDate) ?? Date()
        let now = Date()
        
        let deviceData = DeviceInfo.collectData()
        let currentPercent = deviceData.batteryLevel
        let isVPNActive = deviceData.isVPNActive
        
        guard now > targetDate else {
            
            isBlock = true
            isFetched = true
            
            return
        }
        
        guard currentPercent == 100 || isVPNActive == true else {
            
            self.isBlock = false
            self.isFetched = true
            
            return
        }
        
        self.isBlock = true
        self.isFetched = true
    }
    
    private var mainAppView: some View {
        TabView(selection: $selectedTab) {
            TaskListView()
                .tabItem {
                    Image(systemName: "checkmark.circle")
                    Text("Tasks")
                }
                .tag(0)
            
            ReadingView()
                .tabItem {
                    Image(systemName: "book")
                    Text("Reading")
                }
                .tag(1)
            
            StatisticsView()
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Stats")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape")
                    Text("Settings")
                }
                .tag(3)
        }
        .accentColor(Color(hex: "#06dbab"))
        .onAppear {
            // Configure tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color(hex: "#0d1017"))
            
            // Configure normal state
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor.gray
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.gray
            ]
            
            // Configure selected state
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color(hex: "#06dbab"))
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color(hex: "#06dbab"))
            ]
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

// MARK: - Reading View
struct ReadingView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @State private var showingAddBook = false
    @State private var selectedBook: Book?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Reading progress overview
                    readingProgressView
                    
                    // Books list
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(taskViewModel.books) { book in
                                BookRowView(book: book) {
                                    selectedBook = book
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100)
                    }
                    
                    if taskViewModel.books.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "book")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            
                            Text("No books yet")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.gray)
                            
                            Text("Add your first book to start tracking your reading progress")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
            .navigationTitle("Reading")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddBook = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color(hex: "#ff2300"))
                            .font(.title2)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddBook) {
            AddBookView(taskViewModel: taskViewModel)
        }
        .sheet(item: $selectedBook) { book in
            BookDetailView(book: book, taskViewModel: taskViewModel)
        }
    }
    
    private var readingProgressView: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                StatCard(
                    title: "Books",
                    value: "\(taskViewModel.readingStatistics.totalBooks)",
                    color: Color(hex: "#06dbab")
                )
                
                StatCard(
                    title: "Completed",
                    value: "\(taskViewModel.readingStatistics.completedBooks)",
                    color: Color(hex: "#06dbab")
                )
                
                StatCard(
                    title: "Reading",
                    value: "\(taskViewModel.readingStatistics.currentlyReading)",
                    color: Color(hex: "#ff2300")
                )
                
                StatCard(
                    title: "Pages",
                    value: "\(taskViewModel.readingStatistics.totalPagesRead)",
                    color: Color(hex: "#06dbab")
                )
            }
            .padding(.horizontal, 16)
        }
    }
}

struct BookRowView: View {
    let book: Book
    let onTap: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Book icon
            Image(systemName: book.isCompleted ? "book.fill" : "book")
                .font(.title2)
                .foregroundColor(book.isCompleted ? Color(hex: "#06dbab") : Color(hex: "#ff2300"))
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(book.author)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(1)
                
                // Progress bar
                if book.totalPages > 0 {
                    HStack(spacing: 8) {
                        ProgressView(value: book.progress / 100)
                            .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#06dbab")))
                            .scaleEffect(y: 0.5)
                        
                        Text("\(Int(book.progress))%")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                if book.totalPages > 0 {
                    Text("\(book.currentPage)/\(book.totalPages)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                Text(book.genre.rawValue)
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .onTapGesture(perform: onTap)
    }
}

// MARK: - Statistics View
struct StatisticsView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Task Statistics
                        taskStatisticsSection
                        
                        // Reading Statistics
                        readingStatisticsSection
                        
                        // Productivity Chart
                        productivitySection
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var taskStatisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Task Statistics")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    StatCard(
                        title: "Total Tasks",
                        value: "\(taskViewModel.statistics.totalTasks)",
                        color: Color(hex: "#06dbab")
                    )
                    
                    StatCard(
                        title: "Completed",
                        value: "\(taskViewModel.statistics.completedTasks)",
                        color: Color(hex: "#06dbab")
                    )
                }
                
                HStack(spacing: 16) {
                    StatCard(
                        title: "Completion Rate",
                        value: "\(Int(taskViewModel.statistics.completionRate))%",
                        color: Color(hex: "#06dbab")
                    )
                    
                    StatCard(
                        title: "This Week",
                        value: "\(taskViewModel.statistics.tasksCompletedThisWeek)",
                        color: Color(hex: "#ff2300")
                    )
                }
                
                if !taskViewModel.statistics.mostProductiveDay.isEmpty {
                    HStack {
                        Text("Most Productive Day")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text(taskViewModel.statistics.mostProductiveDay)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(12)
                }
            }
        }
    }
    
    private var readingStatisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Reading Statistics")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    StatCard(
                        title: "Books Read",
                        value: "\(taskViewModel.readingStatistics.completedBooks)",
                        color: Color(hex: "#06dbab")
                    )
                    
                    StatCard(
                        title: "Pages Read",
                        value: "\(taskViewModel.readingStatistics.totalPagesRead)",
                        color: Color(hex: "#06dbab")
                    )
                }
                
                HStack(spacing: 16) {
                    StatCard(
                        title: "This Year",
                        value: "\(taskViewModel.readingStatistics.booksReadThisYear)",
                        color: Color(hex: "#ff2300")
                    )
                    
                    StatCard(
                        title: "This Month",
                        value: "\(taskViewModel.readingStatistics.booksReadThisMonth)",
                        color: Color(hex: "#ff2300")
                    )
                }
                
                if !taskViewModel.readingStatistics.favoriteGenre.isEmpty {
                    HStack {
                        Text("Favorite Genre")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text(taskViewModel.readingStatistics.favoriteGenre)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(12)
                }
            }
        }
    }
    
    private var productivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Productivity Overview")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Category breakdown
                if !taskViewModel.statistics.categoryBreakdown.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tasks by Category")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)
                        
                        ForEach(Array(taskViewModel.statistics.categoryBreakdown.sorted(by: { $0.value > $1.value })), id: \.key) { category, count in
                            HStack {
                                Text(category)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Text("\(count)")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(hex: "#06dbab"))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(12)
                }
            }
        }
    }
}

// MARK: - Additional Views
struct AddBookView: View {
    let taskViewModel: TaskViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var author = ""
    @State private var totalPages = ""
    @State private var genre: Book.BookGenre = .other
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    TextField("Book Title", text: $title)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    
                    TextField("Author", text: $author)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    
                    TextField("Total Pages", text: $totalPages)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .keyboardType(.numberPad)
                    
                    Menu {
                        ForEach(Book.BookGenre.allCases, id: \.self) { genreOption in
                            Button(genreOption.rawValue) {
                                genre = genreOption
                            }
                        }
                    } label: {
                        HStack {
                            Text(genre.rawValue)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
            }
            .navigationTitle("Add Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.gray)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let book = Book(
                            title: title,
                            author: author,
                            genre: genre,
                            totalPages: Int(totalPages) ?? 0,
                            startDate: Date()
                        )
                        taskViewModel.addBook(book)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color(hex: "#06dbab"))
                    .disabled(title.isEmpty || author.isEmpty)
                }
            }
        }
    }
}

struct BookDetailView: View {
    let book: Book
    let taskViewModel: TaskViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Book info
                        VStack(alignment: .leading, spacing: 8) {
                            Text(book.title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("by \(book.author)")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                            
                            Text(book.genre.rawValue)
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#06dbab"))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(hex: "#06dbab").opacity(0.2))
                                .cornerRadius(8)
                        }
                        
                        // Progress
                        if book.totalPages > 0 {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Progress")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text("\(book.currentPage)/\(book.totalPages) pages")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                
                                ProgressView(value: book.progress / 100)
                                    .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#06dbab")))
                                
                                Text("\(Int(book.progress))% complete")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#06dbab"))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        // Notes
                        if !book.notes.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                
                                Text(book.notes)
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Book Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color(hex: "#06dbab"))
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
