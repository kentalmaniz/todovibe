
import SwiftUI

struct ContentView: View {
    @StateObject private var todoViewModel = TodoViewModel()
    @State private var newTodoTitle = ""
    @State private var showingAddTodo = false
    @State private var searchText = ""
    @State private var selectedFilter: FilterType = .all
    @FocusState private var isInputFocused: Bool
    
    enum FilterType {
        case all, active, completed
        
        var title: String {
            switch self {
            case .all: return "All"
            case .active: return "Active"
            case .completed: return "Done"
            }
        }
    }
    
    var filteredTodos: [Todo] {
        let filtered = todoViewModel.todos.filter { todo in
            if searchText.isEmpty {
                return true
            } else {
                return todo.title.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        switch selectedFilter {
        case .all:
            return filtered
        case .active:
            return filtered.filter { !$0.isCompleted }
        case .completed:
            return filtered.filter { $0.isCompleted }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Stats Bar
                    statsBar
                    
                    // Filter Pills
                    filterPills
                    
                    // Add Todo Input Area
                    addTodoInput
                    
                    // Todo List
                    if filteredTodos.isEmpty {
                        emptyStateView
                    } else {
                        todoList
                    }
                }
            }
            .navigationTitle("My Tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { todoViewModel.deleteAllTodos() }) {
                            Label("Delete All", systemImage: "trash")
                                .foregroundColor(.red)
                        }
                        
                        Button(action: { todoViewModel.deleteCompletedTodos() }) {
                            Label("Delete Completed", systemImage: "checkmark.circle")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                    }
                }
            }
        }
    }
    
    // MARK: - Stats Bar
    private var statsBar: some View {
        HStack {
            StatCard(
                title: "Total",
                value: "\(todoViewModel.todos.count)",
                color: .blue,
                icon: "list.bullet"
            )
            
            StatCard(
                title: "Active",
                value: "\(todoViewModel.activeCount)",
                color: .orange,
                icon: "circle"
            )
            
            StatCard(
                title: "Completed",
                value: "\(todoViewModel.completedCount)",
                color: .green,
                icon: "checkmark.circle"
            )
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
    
    // MARK: - Filter Pills
    private var filterPills: some View {
        HStack(spacing: 12) {
            ForEach([FilterType.all, .active, .completed], id: \.self) { filter in
                FilterPill(
                    title: filter.title,
                    isSelected: selectedFilter == filter,
                    count: filterCount(for: filter)
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedFilter = filter
                    }
                }
            }
            
            Spacer()
            
            // Search Button
            if !searchText.isEmpty || !todoViewModel.todos.isEmpty {
                Button(action: { withAnimation { searchText = "" } }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }
    
    // MARK: - Add Todo Input
    private var addTodoInput: some View {
        HStack(spacing: 12) {
            // Animated input field
            HStack {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(newTodoTitle.isEmpty ? .gray.opacity(0.5) : .blue)
                    .font(.title3)
                
                TextField("What needs to be done?", text: $newTodoTitle)
                    .textFieldStyle(PlainTextFieldStyle())
                    .focused($isInputFocused)
                    .onSubmit {
                        addTodo()
                    }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            )
            
            // Add Button with animation
            Button(action: addTodo) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(newTodoTitle.isEmpty ? .gray.opacity(0.3) : .blue)
                    .scaleEffect(newTodoTitle.isEmpty ? 0.9 : 1.0)
                    .animation(.spring(response: 0.3), value: newTodoTitle.isEmpty)
            }
            .disabled(newTodoTitle.isEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }
    
    // MARK: - Todo List
    private var todoList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredTodos) { todo in
                    TodoCardView(
                        todo: todo,
                        viewModel: todoViewModel,
                        onToggle: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                todoViewModel.toggleTodoCompletion(todo)
                            }
                        }
                    )
                    .transition(.scale.combined(with: .opacity))
                }
                .onDelete(perform: deleteTodos)
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: selectedFilter == .completed ? "checkmark.circle" : "clipboard")
                .font(.system(size: 70))
                .foregroundColor(.gray.opacity(0.5))
            
            Text(emptyStateMessage)
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.gray)
            
            if selectedFilter != .all {
                Button("Show all tasks") {
                    withAnimation {
                        selectedFilter = .all
                    }
                }
                .font(.subheadline)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(20)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var emptyStateMessage: String {
        if searchText.isEmpty {
            switch selectedFilter {
            case .all:
                return todoViewModel.todos.isEmpty ? "No tasks yet.\nAdd your first task above!" : "No tasks found"
            case .active:
                return "No active tasks!\nGreat job staying on top of things! 🎉"
            case .completed:
                return "No completed tasks yet.\nComplete some tasks to see them here!"
            }
        } else {
            return "No tasks matching\n\"\(searchText)\""
        }
    }
    
    private func addTodo() {
        guard !newTodoTitle.isEmpty else { return }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            todoViewModel.addTodo(title: newTodoTitle)
            newTodoTitle = ""
            isInputFocused = false
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func deleteTodos(at offsets: IndexSet) {
        withAnimation {
            todoViewModel.deleteTodos(at: offsets)
        }
    }
    
    private func filterCount(for filter: FilterType) -> Int {
        switch filter {
        case .all:
            return todoViewModel.todos.count
        case .active:
            return todoViewModel.activeCount
        case .completed:
            return todoViewModel.completedCount
        }
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color(.systemBackground))
                .shadow(color: color.opacity(0.2), radius: 5, x: 0, y: 2)
        )
    }
}

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.white.opacity(0.3) : Color.gray.opacity(0.2))
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? Color.blue : Color.gray.opacity(0.1))
            )
            .foregroundColor(isSelected ? .white : .primary)
        }
    }
}

struct TodoCardView: View {
    let todo: Todo
    @ObservedObject var viewModel: TodoViewModel
    let onToggle: () -> Void
    @State private var isEditing = false
    @State private var editedTitle: String
    
    init(todo: Todo, viewModel: TodoViewModel, onToggle: @escaping () -> Void) {
        self.todo = todo
        self.viewModel = viewModel
        self.onToggle = onToggle
        _editedTitle = State(initialValue: todo.title)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Checkmark Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    onToggle()
                }
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(todo.isCompleted ? .warning : .success)
            }) {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(todo.isCompleted ? .green : .gray)
                    .scaleEffect(todo.isCompleted ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3), value: todo.isCompleted)
            }
            
            // Todo Content
            if isEditing {
                TextField("Edit task", text: $editedTitle, onCommit: {
                    withAnimation {
                        viewModel.updateTodo(todo, newTitle: editedTitle)
                        isEditing = false
                    }
                })
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.vertical, 4)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(todo.title)
                        .font(.body)
                        .strikethrough(todo.isCompleted)
                        .foregroundColor(todo.isCompleted ? .gray : .primary)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "calendar")
                            .font(.caption2)
                        Text(todo.createdAt, style: .date)
                            .font(.caption2)
                        
                        if todo.isCompleted {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.caption2)
                                .foregroundColor(.green)
                        }
                    }
                    .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Edit Button
            if !todo.isCompleted && !isEditing {
                Button(action: {
                    withAnimation {
                        isEditing.toggle()
                    }
                }) {
                    Image(systemName: "pencil.circle")
                        .font(.title3)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .contextMenu {
            Button(action: {
                withAnimation {
                    viewModel.toggleTodoCompletion(todo)
                }
            }) {
                Label(todo.isCompleted ? "Mark Incomplete" : "Mark Complete",
                      systemImage: todo.isCompleted ? "circle" : "checkmark")
            }
            
            Button(action: {
                withAnimation {
                    isEditing = true
                }
            }) {
                Label("Edit", systemImage: "pencil")
            }
            
            Button(role: .destructive, action: {
                withAnimation {
                    viewModel.deleteTodo(todo)
                }
            }) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
