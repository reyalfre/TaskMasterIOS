//
//  Components.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//

import SwiftUI

// MARK: - Priority Badge
struct PriorityBadge: View {
    let priority: TodoTask.Priority

    private var color: Color {
        switch priority {
        case .low:      return .green
        case .medium:   return .orange
        case .high:     return .red
        case .critical: return .purple
        }
    }

    var body: some View {
        Label(priority.displayName, systemImage: priorityIcon)
            .font(.caption.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.12), in: Capsule())
    }

    private var priorityIcon: String {
        switch priority {
        case .low:      return "arrow.down.circle"
        case .medium:   return "minus.circle"
        case .high:     return "arrow.up.circle"
        case .critical: return "exclamationmark.circle.fill"
        }
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let status: TodoTask.Status

    private var color: Color {
        switch status {
        case .pending:    return .gray
        case .inProgress: return .blue
        case .completed:  return .green
        case .cancelled:  return .red
        }
    }

    private var icon: String {
        switch status {
        case .pending:    return "clock"
        case .inProgress: return "play.circle"
        case .completed:  return "checkmark.circle.fill"
        case .cancelled:  return "xmark.circle"
        }
    }

    var body: some View {
        Label(status.displayName, systemImage: icon)
            .font(.caption)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.1), in: Capsule())
    }
}

// MARK: - Due Date Label
struct DueDateLabel: View {
    let date: Date
    private var isOverdue: Bool { date < Date() }

    var body: some View {
        Label {
            Text(date.formatted(date: .abbreviated, time: .omitted))
        } icon: {
            Image(systemName: isOverdue ? "exclamationmark.clock" : "calendar")
        }
        .font(.caption)
        .foregroundStyle(isOverdue ? .red : .secondary)
    }
}

// MARK: - Tags Row
struct TagsRow: View {
    let tags: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(tags, id: \.self) { tag in
                    Text("#\(tag)")
                        .font(.caption2.bold())
                        .foregroundStyle(.blue)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.blue.opacity(0.1), in: Capsule())
                }
            }
        }
    }
}

