import Foundation
import SwiftUI

class TodoViewModel: ObservableObject {
    @Published var todos: [Todo] = []
    private let saveKey = "savedTodos"
    
    init() {
        loadTodos()
    }
    
    func addTodo(title: String) {
        let newTodo = Todo(title: title)
        todos.append(newTodo)
        saveTodos()
    }
    
    func deleteTodos(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
        saveTodos()
    }
    
    func deleteTodo(_ todo: Todo) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos.remove(at: index)
            saveTodos()
        }
    }
    
    func toggleTodoCompletion(_ todo: Todo) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index].isCompleted.toggle()
            saveTodos()
        }
    }
    
    func updateTodo(_ todo: Todo, newTitle: String) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index].title = newTitle
            saveTodos()
        }
    }
    
    func deleteAllTodos() {
        todos.removeAll()
        saveTodos()
    }
    
    func deleteCompletedTodos() {
        todos.removeAll { $0.isCompleted }
        saveTodos()
    }
    
    var activeCount: Int {
        todos.filter { !$0.isCompleted }.count
    }
    
    var completedCount: Int {
        todos.filter { $0.isCompleted }.count
    }
    
    // MARK: - Private Methods
    private func saveTodos() {
        if let encoded = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func loadTodos() {
        if let savedData = UserDefaults.standard.data(forKey: saveKey),
           let decodedTodos = try? JSONDecoder().decode([Todo].self, from: savedData) {
            todos = decodedTodos
        }
    }
}
