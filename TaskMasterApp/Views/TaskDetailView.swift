//
//  Taskdetailview.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//

import SwiftUI

struct TaskDetailView: View {

    let task: TodoTask
    var onUpdateStatus: (TodoTask, TodoTask.Status) async -> Void
    var onDelete: (UUID) async -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var showingStatusPicker = false

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        PriorityBadge(priority: task.priority)
                        Spacer()
                        StatusBadge(status: task.status)
                    }
                    Text(task.title)
                        .font(.title2.bold())
                    if !task.description.isEmpty {
                        Text(task.description)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }

            Section("Details") {
                if let dueDate = task.dueDate {
                    LabeledContent("Due date") {
                        Text(dueDate.formatted(date: .abbreviated, time: .omitted))
                            .foregroundStyle(dueDate < Date() ? .red : .primary)
                    }
                }
                LabeledContent("Created") {
                    Text(task.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .foregroundStyle(.secondary)
                }
                if !task.tags.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Tags")
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                        TagsRow(tags: task.tags)
                    }
                }
            }

            if !task.status.isTerminal {
                Section {
                    Button {
                        showingStatusPicker = true
                    } label: {
                        Label("Change status", systemImage: "arrow.triangle.2.circlepath")
                    }

                    Button(role: .destructive) {
                        Task {
                            await onUpdateStatus(task, .cancelled)
                            dismiss()
                        }
                    } label: {
                        Label("Cancel task", systemImage: "xmark.circle")
                    }
                }
            }

            Section {
                Button(role: .destructive) {
                    Task {
                        await onDelete(task.id)
                        dismiss()
                    }
                } label: {
                    Label("Delete task", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Task Details")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Change Status", isPresented: $showingStatusPicker, titleVisibility: .visible) {
            ForEach(TodoTask.Status.allCases.filter { !$0.isTerminal }, id: \.self) { status in
                Button(status.displayName) {
                    Task { await onUpdateStatus(task, status) }
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

