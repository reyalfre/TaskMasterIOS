//
//  TaskRepository.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//

import Foundation

// MARK: - Protocol
protocol TaskRepositoryProtocol {
    func fetchTasks() async throws -> [TodoTask]
    func save(task: TodoTask) async throws -> TodoTask
    func delete(taskId: UUID) async throws
    func update(task: TodoTask) async throws -> TodoTask
}

// MARK: - Concrete Implementation
final class TaskRepository: TaskRepositoryProtocol {

    private let networkService: NetworkServiceProtocol
    private let localStore: LocalTaskStoreProtocol

    init(networkService: NetworkServiceProtocol, localStore: LocalTaskStoreProtocol) {
        self.networkService = networkService
        self.localStore = localStore
    }

    func fetchTasks() async throws -> [TodoTask] {
        let localTasks = try await localStore.loadAll()
        if !localTasks.isEmpty { return localTasks }
        do {
            let remoteTasks: [TodoTask] = try await networkService.request(TaskEndpoint.list)
            try await localStore.saveAll(remoteTasks)
            return remoteTasks
        } catch {
            // Offline-first fallback when the backend is unreachable (e.g. placeholder host).
            let fallback = TodoTask.mockTasks
            try? await localStore.saveAll(fallback)
            return fallback
        }
    }

    func save(task: TodoTask) async throws -> TodoTask {
        do {
            let saved: TodoTask = try await networkService.request(TaskEndpoint.create(task))
            try await localStore.save(saved)
            return saved
        } catch {
            // Allow creating tasks offline (persist locally).
            try await localStore.save(task)
            return task
        }
    }

    func delete(taskId: UUID) async throws {
        let _: TodoTask? = try? await networkService.request(TaskEndpoint.delete(taskId))
        try await localStore.delete(id: taskId)
    }

    func update(task: TodoTask) async throws -> TodoTask {
        do {
            let updated: TodoTask = try await networkService.request(TaskEndpoint.update(task))
            try await localStore.save(updated)
            return updated
        } catch {
            // Allow updating tasks offline (persist locally).
            try await localStore.save(task)
            return task
        }
    }
}

