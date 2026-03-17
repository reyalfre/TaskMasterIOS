//
//  CreateTaskView.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//


import SwiftUI

struct CreateTaskView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var description: String = ""
    @State private var priority: TodoTask.Priority = .medium
    @State private var hasDueDate: Bool = false
    @State private var dueDate: Date = Date().addingTimeInterval(86400)
    @State private var isSubmitting: Bool = false

    let onCreate: (String, String, TodoTask.Priority, Date?) async -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Task info") {
                    TextField("Title *", text: $title)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Priority") {
                    Picker("Priority", selection: $priority) {
                        ForEach(TodoTask.Priority.allCases, id: \.self) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Due date") {
                    Toggle("Set due date", isOn: $hasDueDate.animation())
                    if hasDueDate {
                        DatePicker(
                            "Due",
                            selection: $dueDate,
                            in: Date()...,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                    }
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        isSubmitting = true
                        Task {
                            await onCreate(title, description, priority, hasDueDate ? dueDate : nil)
                            dismiss()
                        }
                    }
                    .bold()
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || isSubmitting)
                }
            }
        }
    }
}

// MARK: - Filter View
struct FilterView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedStatus: TodoTask.Status?
    @Binding var selectedPriority: TodoTask.Priority?

    var body: some View {
        NavigationStack {
            Form {
                Section("Status") {
                    ForEach(TodoTask.Status.allCases, id: \.self) { status in
                        HStack {
                            Text(status.displayName)
                            Spacer()
                            if selectedStatus == status {
                                Image(systemName: "checkmark").foregroundStyle(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedStatus = (selectedStatus == status) ? nil : status
                        }
                    }
                }

                Section("Priority") {
                    ForEach(TodoTask.Priority.allCases, id: \.self) { priority in
                        HStack {
                            PriorityBadge(priority: priority)
                            Spacer()
                            if selectedPriority == priority {
                                Image(systemName: "checkmark").foregroundStyle(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedPriority = (selectedPriority == priority) ? nil : priority
                        }
                    }
                }

                Section {
                    Button("Clear filters", role: .destructive) {
                        selectedStatus = nil
                        selectedPriority = nil
                        dismiss()
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

