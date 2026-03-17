//
//  Task.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//


import Foundation

// MARK: - Task Model
struct TodoTask: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var description: String
    var priority: Priority
    var status: Status
    var dueDate: Date?
    var createdAt: Date
    var tags: [String]

    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        priority: Priority = .medium,
        status: Status = .pending,
        dueDate: Date? = nil,
        tags: [String] = []
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.priority = priority
        self.status = status
        self.dueDate = dueDate
        self.createdAt = Date()
        self.tags = tags
    }
}

// MARK: - Nested Types
extension TodoTask {
    enum Priority: String, Codable, CaseIterable {
        case low, medium, high, critical

        var displayName: String {
            rawValue.capitalized
        }

        var colorHex: String {
            switch self {
            case .low:      return "#34C759"
            case .medium:   return "#FF9500"
            case .high:     return "#FF3B30"
            case .critical: return "#AF52DE"
            }
        }
    }

    enum Status: String, Codable, CaseIterable {
        case pending, inProgress, completed, cancelled

        var displayName: String {
            switch self {
            case .pending:    return "Pending"
            case .inProgress: return "In Progress"
            case .completed:  return "Completed"
            case .cancelled:  return "Cancelled"
            }
        }

        var isTerminal: Bool {
            self == .completed || self == .cancelled
        }
    }
}

// MARK: - Mock Data
extension TodoTask {
    static let mockTasks: [TodoTask] = [
        TodoTask(title: "Design system audit", description: "Review all UI components for consistency", priority: .high, status: .inProgress, dueDate: Date().addingTimeInterval(86400 * 3), tags: ["design", "ui"]),
        TodoTask(title: "Refactor networking layer", description: "Migrate to async/await patterns", priority: .critical, status: .pending, dueDate: Date().addingTimeInterval(86400), tags: ["swift", "backend"]),
        TodoTask(title: "Write unit tests for TaskRepository", description: "Coverage target: 80%+", priority: .medium, status: .pending, dueDate: Date().addingTimeInterval(86400 * 5), tags: ["testing"]),
        TodoTask(title: "Update onboarding flow", description: "Align with iOS 17 design guidelines", priority: .low, status: .completed, tags: ["design"]),
        TodoTask(title: "Fix crash on deep link", description: "Reported in v2.3.1 by QA", priority: .critical, status: .inProgress, dueDate: Date(), tags: ["bug"]),
    ]
}

