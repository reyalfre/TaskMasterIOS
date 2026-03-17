//
//  TaskListViewModel.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//

import Foundation
import Combine

// MARK: - ViewState
enum ViewState<T> {
    case idle
    case loading
    case success(T)
    case failure(Error)
}

// MARK: - ViewModel
@MainActor
final class TaskListViewModel: ObservableObject {

    // MARK: - Published State
    @Published private(set) var viewState: ViewState<[TodoTask]> = .idle
    @Published private(set) var filteredTasks: [TodoTask] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: TodoTask.Status? = nil
    @Published var selectedPriority: TodoTask.Priority? = nil

    // MARK: - Private
    private var allTasks: [TodoTask] = []
    private var cancellables = Set<AnyCancellable>()
    private let repository: TaskRepositoryProtocol

    init(repository: TaskRepositoryProtocol) {
        self.repository = repository
        bindFilters()
    }

    // MARK: - Intents
    func loadTasks() async {
        viewState = .loading
        do {
            allTasks = try await repository.fetchTasks()
            viewState = .success(allTasks)
            applyFilters()
        } catch {
            viewState = .failure(error)
        }
    }

    func createTask(title: String, description: String, priority: TodoTask.Priority, dueDate: Date?) async {
        let newTask = TodoTask(title: title, description: description, priority: priority, dueDate: dueDate)
        do {
            let saved = try await repository.save(task: newTask)
            allTasks.append(saved)
            applyFilters()
        } catch {
            viewState = .failure(error)
        }
    }

    func updateStatus(task: TodoTask, newStatus: TodoTask.Status) async {
        var updated = task
        updated.status = newStatus
        do {
            let result = try await repository.update(task: updated)
            if let index = allTasks.firstIndex(where: { $0.id == result.id }) {
                allTasks[index] = result
            }
            applyFilters()
        } catch {
            viewState = .failure(error)
        }
    }

    func deleteTask(id: UUID) async {
        do {
            try await repository.delete(taskId: id)
            allTasks.removeAll { $0.id == id }
            applyFilters()
        } catch {
            viewState = .failure(error)
        }
    }

    // MARK: - Computed
    var taskCountByStatus: [TodoTask.Status: Int] {
        Dictionary(grouping: allTasks, by: \.status).mapValues(\.count)
    }

    // MARK: - Private Helpers
    private func bindFilters() {
        Publishers.CombineLatest3($searchText, $selectedFilter, $selectedPriority)
            .debounce(for: .milliseconds(250), scheduler: RunLoop.main)
            .sink { [weak self] _, _, _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }

    private func applyFilters() {
        var tasks = allTasks

        if !searchText.isEmpty {
            tasks = tasks.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }
        if let status = selectedFilter {
            tasks = tasks.filter { $0.status == status }
        }
        if let priority = selectedPriority {
            tasks = tasks.filter { $0.priority == priority }
        }

        filteredTasks = tasks.sorted {
            let priorityOrder: [TodoTask.Priority] = [.critical, .high, .medium, .low]
            let i0 = priorityOrder.firstIndex(of: $0.priority) ?? 0
            let i1 = priorityOrder.firstIndex(of: $1.priority) ?? 0
            return i0 < i1
        }
    }
}

