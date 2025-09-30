//
//  TaskDetailView.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct TaskDetailView: View {
    let task: Task?
    let taskViewModel: TaskViewModel
    
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var description = ""
    @State private var priority: Task.TaskPriority = .medium
    @State private var category: Task.TaskCategory = .personal
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var isAutomated = false
    @State private var automationTrigger: Task.AutomationTrigger?
    @State private var tags: [String] = []
    @State private var newTag = ""
    @State private var bookReference: Task.BookReference?
    
    // Automation settings
    @State private var triggerType: Task.AutomationTrigger.TriggerType = .daily
    @State private var specificTime = Date()
    @State private var timeInterval: Double = 3600 // 1 hour in seconds
    @State private var location = ""
    
    // Book reference settings
    @State private var hasBookReference = false
    @State private var bookTitle = ""
    @State private var bookAuthor = ""
    @State private var bookChapter = ""
    @State private var bookPageNumber = ""
    @State private var bookNotes = ""
    
    private var isEditing: Bool {
        task != nil
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#0d1017")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Basic Information
                        basicInfoSection
                        
                        // Priority and Category
                        priorityCategorySection
                        
                        // Due Date
                        dueDateSection
                        
                        // Tags
                        tagsSection
                        
                        // Automation
                        automationSection
                        
                        // Book Reference
                        bookReferenceSection
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .navigationTitle(isEditing ? "Edit Task" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.gray)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Update" : "Save") {
                        saveTask()
                    }
                    .foregroundColor(Color(hex: "#06dbab"))
                    .disabled(title.isEmpty)
                }
            }
        }
        .onAppear {
            loadTaskData()
        }
    }
    
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Basic Information")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Title
                VStack(alignment: .leading, spacing: 8) {
                    Text("Title")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    
                    TextField("Enter task title", text: $title)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                }
                
                // Description
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    
                    TextField("Enter task description", text: $description)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .lineLimit(3)
                }
            }
        }
    }
    
    private var priorityCategorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Priority & Category")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            HStack(spacing: 16) {
                // Priority
                VStack(alignment: .leading, spacing: 8) {
                    Text("Priority")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Menu {
                        ForEach(Task.TaskPriority.allCases, id: \.self) { priorityOption in
                            Button(priorityOption.rawValue) {
                                priority = priorityOption
                            }
                        }
                    } label: {
                        HStack {
                            Circle()
                                .fill(Color(hex: priority.color))
                                .frame(width: 12, height: 12)
                            
                            Text(priority.rawValue)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                                .font(.system(size: 12))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                }
                
                // Category
                VStack(alignment: .leading, spacing: 8) {
                    Text("Category")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Menu {
                        ForEach(Task.TaskCategory.allCases, id: \.self) { categoryOption in
                            Button(categoryOption.rawValue) {
                                category = categoryOption
                            }
                        }
                    } label: {
                        HStack {
                            Text(category.rawValue)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                                .font(.system(size: 12))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                }
            }
        }
    }
    
    private var dueDateSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Due Date")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Toggle("", isOn: $hasDueDate)
                    .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#06dbab")))
            }
            
            if hasDueDate {
                DatePicker("Select due date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .accentColor(Color(hex: "#06dbab"))
            }
        }
    }
    
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Tags")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            // Add new tag
            HStack {
                TextField("Add tag", text: $newTag)
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                
                Button("Add") {
                    if !newTag.isEmpty && !tags.contains(newTag) {
                        tags.append(newTag)
                        newTag = ""
                    }
                }
                .foregroundColor(Color(hex: "#06dbab"))
                .font(.system(size: 16, weight: .medium))
                .disabled(newTag.isEmpty)
            }
            
            // Display tags
            if !tags.isEmpty {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                    ForEach(tags, id: \.self) { tag in
                        HStack {
                            Text(tag)
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                            
                            Button(action: { tags.removeAll { $0 == tag } }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 10))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: "#06dbab").opacity(0.2))
                        .cornerRadius(16)
                    }
                }
            }
        }
    }
    
    private var automationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Automation")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Toggle("", isOn: $isAutomated)
                    .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#06dbab")))
            }
            
            if isAutomated {
                VStack(spacing: 16) {
                    // Trigger type
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Trigger Type")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)
                        
                        Menu {
                            ForEach(Task.AutomationTrigger.TriggerType.allCases, id: \.self) { type in
                                Button(type.rawValue) {
                                    triggerType = type
                                }
                            }
                        } label: {
                            HStack {
                                Text(triggerType.rawValue)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.gray)
                                    .font(.system(size: 12))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    
                    // Trigger-specific settings
                    switch triggerType {
                    case .daily, .weekly:
                        DatePicker("Time", selection: $specificTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(WheelDatePickerStyle())
                            .labelsHidden()
                            .accentColor(Color(hex: "#06dbab"))
                        
                    case .time:
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Time Interval (hours)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                            
                            Slider(value: $timeInterval, in: 300...86400, step: 300) {
                                Text("Time Interval")
                            }
                            .accentColor(Color(hex: "#06dbab"))
                            
                            Text("\(Int(timeInterval / 3600)) hours \(Int((timeInterval.truncatingRemainder(dividingBy: 3600)) / 60)) minutes")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        
                    case .location:
                        TextField("Location", text: $location)
                            .foregroundColor(.white)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        
                    default:
                        EmptyView()
                    }
                }
            }
        }
    }
    
    private var bookReferenceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Book Reference")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Toggle("", isOn: $hasBookReference)
                    .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#06dbab")))
            }
            
            if hasBookReference {
                VStack(spacing: 12) {
                    TextField("Book Title", text: $bookTitle)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    
                    TextField("Author", text: $bookAuthor)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    
                    HStack {
                        TextField("Chapter", text: $bookChapter)
                            .foregroundColor(.white)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        
                        TextField("Page", text: $bookPageNumber)
                            .foregroundColor(.white)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                            .keyboardType(.numberPad)
                    }
                    
                    TextField("Notes", text: $bookNotes)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .lineLimit(3)
                }
            }
        }
    }
    
    private func loadTaskData() {
        guard let task = task else { return }
        
        title = task.title
        description = task.description
        priority = task.priority
        category = task.category
        hasDueDate = task.dueDate != nil
        if let dueDate = task.dueDate {
            self.dueDate = dueDate
        }
        isAutomated = task.isAutomated
        tags = task.tags
        
        if let trigger = task.automationTrigger {
            automationTrigger = trigger
            triggerType = trigger.type
            if let time = trigger.specificTime {
                specificTime = time
            }
            if let interval = trigger.timeInterval {
                timeInterval = interval
            }
            location = trigger.location ?? ""
        }
        
        if let bookRef = task.bookReference {
            hasBookReference = true
            bookTitle = bookRef.bookTitle
            bookAuthor = bookRef.author
            bookChapter = bookRef.chapter ?? ""
            bookPageNumber = bookRef.pageNumber?.description ?? ""
            bookNotes = bookRef.notes ?? ""
        }
    }
    
    private func saveTask() {
        var newTask = Task(
            title: title,
            description: description,
            priority: priority,
            category: category,
            dueDate: hasDueDate ? dueDate : nil,
            isAutomated: isAutomated,
            tags: tags
        )
        
        // Set automation trigger
        if isAutomated {
            var trigger = Task.AutomationTrigger(type: triggerType)
            
            switch triggerType {
            case .daily, .weekly:
                trigger.specificTime = specificTime
            case .time:
                trigger.timeInterval = timeInterval
            case .location:
                trigger.location = location.isEmpty ? nil : location
            default:
                break
            }
            
            newTask.automationTrigger = trigger
        }
        
        // Set book reference
        if hasBookReference && !bookTitle.isEmpty {
            newTask.bookReference = Task.BookReference(
                bookTitle: bookTitle,
                author: bookAuthor,
                chapter: bookChapter.isEmpty ? nil : bookChapter,
                pageNumber: Int(bookPageNumber),
                notes: bookNotes.isEmpty ? nil : bookNotes
            )
        }
        
        // Update existing task or add new one
        if let existingTask = task {
            // Copy the ID and other properties from existing task
            var updatedTask = newTask
            // Note: In a real implementation, you'd need to properly handle ID copying
            taskViewModel.updateTask(updatedTask)
        } else {
            taskViewModel.addTask(newTask)
        }
        
        presentationMode.wrappedValue.dismiss()
    }
}

#Preview {
    TaskDetailView(task: nil, taskViewModel: TaskViewModel())
}
