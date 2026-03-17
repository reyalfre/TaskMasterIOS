//
//  Localtaskstore.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//

import Foundation

// MARK: - Protocol
protocol LocalTaskStoreProtocol {
    func loadAll() async throws -> [TodoTask]
    func saveAll(_ tasks: [TodoTask]) async throws
    func save(_ task: TodoTask) async throws
    func delete(id: UUID) async throws
}

// MARK: - UserDefaults-backed Store
final class LocalTaskStore: LocalTaskStoreProtocol {

    private let defaults: UserDefaults
    private let storageKey = "taskmaster.tasks"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadAll() async throws -> [TodoTask] {
        guard let data = defaults.data(forKey: storageKey) else { return [] }
        return try decoder.decode([TodoTask].self, from: data)
    }

    func saveAll(_ tasks: [TodoTask]) async throws {
        let data = try encoder.encode(tasks)
        defaults.set(data, forKey: storageKey)
    }

    func save(_ task: TodoTask) async throws {
        var tasks = try await loadAll()
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
        } else {
            tasks.append(task)
        }
        try await saveAll(tasks)
    }

    func delete(id: UUID) async throws {
        var tasks = try await loadAll()
        tasks.removeAll { $0.id == id }
        try await saveAll(tasks)
    }
}

// MARK: - In-memory Mock (for previews)
final class MockLocalStore: LocalTaskStoreProtocol {
    var tasks: [TodoTask] = []

    func loadAll() async throws -> [TodoTask] { tasks }
    func saveAll(_ tasks: [TodoTask]) async throws { self.tasks = tasks }
    func save(_ task: TodoTask) async throws {
        if let i = tasks.firstIndex(where: { $0.id == task.id }) { tasks[i] = task }
        else { tasks.append(task) }
    }
    func delete(id: UUID) async throws { tasks.removeAll { $0.id == id } }
}

