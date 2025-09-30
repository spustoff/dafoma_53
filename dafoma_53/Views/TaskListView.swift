//
//  TaskListView.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct TaskListView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @State private var showingAddTask = false
    @State private var showingFilters = false
    @State private var selectedTask: Task?
    @State private var showingTaskDetail = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header with search and filters
                    headerView
                    
                    // Quick stats
                    quickStatsView
                    
                    // Task sections
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            // Overdue tasks
                            if !taskViewModel.overdueTasks.isEmpty {
                                taskSectionView(
                                    title: "Overdue",
                                    tasks: taskViewModel.overdueTasks,
                                    color: Color(hex: "#ff2300")
                                )
                            }
                            
                            // Today's tasks
                            if !taskViewModel.todayTasks.isEmpty {
                                taskSectionView(
                                    title: "Today",
                                    tasks: taskViewModel.todayTasks,
                                    color: Color(hex: "#06dbab")
                                )
                            }
                            
                            // Upcoming tasks
                            if !taskViewModel.upcomingTasks.isEmpty {
                                taskSectionView(
                                    title: "Upcoming",
                                    tasks: taskViewModel.upcomingTasks,
                                    color: Color.gray
                                )
                            }
                            
                            // All filtered tasks
                            taskSectionView(
                                title: "All Tasks",
                                tasks: taskViewModel.filteredTasks,
                                color: Color(hex: "#06dbab")
                            )
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingFilters = true }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTask = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color(hex: "#ff2300"))
                            .font(.title2)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            TaskDetailView(task: nil, taskViewModel: taskViewModel)
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task, taskViewModel: taskViewModel)
        }
        .sheet(isPresented: $showingFilters) {
            TaskFiltersView(taskViewModel: taskViewModel)
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search tasks...", text: $taskViewModel.searchText)
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                
                if !taskViewModel.searchText.isEmpty {
                    Button(action: { taskViewModel.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal, 16)
        }
        .padding(.top, 8)
    }
    
    private var quickStatsView: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Total",
                value: "\(taskViewModel.statistics.totalTasks)",
                color: Color(hex: "#06dbab")
            )
            
            StatCard(
                title: "Completed",
                value: "\(taskViewModel.statistics.completedTasks)",
                color: Color(hex: "#06dbab")
            )
            
            StatCard(
                title: "Pending",
                value: "\(taskViewModel.statistics.pendingTasks)",
                color: Color(hex: "#ff2300")
            )
            
            StatCard(
                title: "Today",
                value: "\(taskViewModel.statistics.tasksCompletedToday)",
                color: Color(hex: "#06dbab")
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    private func taskSectionView(title: String, tasks: [Task], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(tasks.count)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.2))
                    .cornerRadius(8)
            }
            
            LazyVStack(spacing: 8) {
                ForEach(tasks) { task in
                    TaskRowView(
                        task: task,
                        onTap: { selectedTask = task },
                        onToggleComplete: { taskViewModel.toggleTaskCompletion(task) }
                    )
                }
            }
        }
    }
}

struct TaskRowView: View {
    let task: Task
    let onTap: () -> Void
    let onToggleComplete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Completion button
            Button(action: onToggleComplete) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(task.isCompleted ? Color(hex: "#06dbab") : .gray)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                // Title
                Text(task.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(task.isCompleted ? .gray : .white)
                    .strikethrough(task.isCompleted)
                
                // Description
                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
                
                // Tags and metadata
                HStack(spacing: 8) {
                    // Priority indicator
                    Circle()
                        .fill(Color(hex: task.priority.color))
                        .frame(width: 8, height: 8)
                    
                    Text(task.category.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    
                    if let dueDate = task.dueDate {
                        Text(formatDate(dueDate))
                            .font(.system(size: 12))
                            .foregroundColor(dueDate < Date() ? Color(hex: "#ff2300") : .gray)
                    }
                    
                    if task.isAutomated {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 10))
                            .foregroundColor(Color(hex: "#06dbab"))
                    }
                    
                    Spacer()
                }
            }
            
            Spacer()
            
            // Action button
            Button(action: onTap) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .onTapGesture(perform: onTap)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        
        if calendar.isDate(date, inSameDayAs: Date()) {
            return "Today"
        } else if calendar.isDate(date, inSameDayAs: calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()) {
            return "Tomorrow"
        } else if calendar.isDate(date, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()) {
            return "Yesterday"
        } else {
            formatter.dateStyle = .short
            return formatter.string(from: date)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct TaskFiltersView: View {
    @ObservedObject var taskViewModel: TaskViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 24) {
                    // Category filter
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Category")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                FilterChip(
                                    title: "All",
                                    isSelected: taskViewModel.selectedCategory == nil,
                                    action: { taskViewModel.selectedCategory = nil }
                                )
                                
                                ForEach(Task.TaskCategory.allCases, id: \.self) { category in
                                    FilterChip(
                                        title: category.rawValue,
                                        isSelected: taskViewModel.selectedCategory == category,
                                        action: { taskViewModel.selectedCategory = category }
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    
                    // Priority filter
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Priority")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                FilterChip(
                                    title: "All",
                                    isSelected: taskViewModel.selectedPriority == nil,
                                    action: { taskViewModel.selectedPriority = nil }
                                )
                                
                                ForEach(Task.TaskPriority.allCases, id: \.self) { priority in
                                    FilterChip(
                                        title: priority.rawValue,
                                        isSelected: taskViewModel.selectedPriority == priority,
                                        action: { taskViewModel.selectedPriority = priority }
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    
                    // Show completed toggle
                    HStack {
                        Text("Show Completed Tasks")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Toggle("", isOn: $taskViewModel.showCompletedTasks)
                            .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#06dbab")))
                    }
                    .padding(.horizontal, 16)
                    
                    Spacer()
                    
                    // Clear filters button
                    Button("Clear All Filters") {
                        taskViewModel.clearFilters()
                    }
                    .foregroundColor(Color(hex: "#ff2300"))
                    .font(.system(size: 16, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#ff2300").opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal, 16)
                }
                .padding(.top, 20)
            }
            .navigationTitle("Filters")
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

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .gray)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color(hex: "#06dbab") : Color.gray.opacity(0.1))
                .cornerRadius(20)
        }
    }
}

#Preview {
    TaskListView()
}
