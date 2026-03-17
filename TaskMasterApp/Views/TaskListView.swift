//
//  Tasklistview.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//

import SwiftUI

struct TaskListView: View {

    @StateObject var viewModel: TaskListViewModel
    @State private var showingCreateSheet = false
    @State private var showingFilterSheet = false

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.viewState {
                case .idle, .loading:
                    ProgressView("Loading tasks…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .failure(let error):
                    ErrorView(message: error.localizedDescription) {
                        await viewModel.loadTasks()
                    }
                case .success:
                    taskContent
                }
            }
            .navigationTitle("TaskMaster")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { toolbarItems }
            .searchable(text: $viewModel.searchText, prompt: "Search tasks, tags…")
            .sheet(isPresented: $showingCreateSheet) {
                CreateTaskView { title, description, priority, dueDate in
                    await viewModel.createTask(
                        title: title,
                        description: description,
                        priority: priority,
                        dueDate: dueDate
                    )
                }
            }
            .sheet(isPresented: $showingFilterSheet) {
                FilterView(
                    selectedStatus: $viewModel.selectedFilter,
                    selectedPriority: $viewModel.selectedPriority
                )
            }
        }
        .task { await viewModel.loadTasks() }
    }

    // MARK: - Subviews
    @ViewBuilder
    private var taskContent: some View {
        VStack(spacing: 0) {
            StatusSummaryBar(counts: viewModel.taskCountByStatus)
                .padding(.horizontal)
                .padding(.vertical, 8)

            if viewModel.filteredTasks.isEmpty {
                EmptyStateView()
            } else {
                List {
                    ForEach(viewModel.filteredTasks) { task in
                        NavigationLink(destination: TaskDetailView(
                            task: task,
                            onUpdateStatus: { task, status in
                                await viewModel.updateStatus(task: task, newStatus: status)
                            },
                            onDelete: { id in
                                await viewModel.deleteTask(id: id)
                            }
                        )) {
                            TaskRowView(task: task)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                Task { await viewModel.deleteTask(id: task.id) }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading) {
                            if task.status != .completed {
                                Button {
                                    Task { await viewModel.updateStatus(task: task, newStatus: .completed) }
                                } label: {
                                    Label("Done", systemImage: "checkmark.circle")
                                }
                                .tint(.green)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .animation(.default, value: viewModel.filteredTasks)
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: { showingCreateSheet = true }) {
                Image(systemName: "plus.circle.fill")
                    .symbolRenderingMode(.hierarchical)
                    .font(.title3)
            }
        }
        ToolbarItem(placement: .topBarLeading) {
            Button(action: { showingFilterSheet = true }) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .symbolRenderingMode(.hierarchical)
                    .font(.title3)
            }
        }
    }
}

// MARK: - Task Row
struct TaskRowView: View {
    let task: TodoTask

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                PriorityBadge(priority: task.priority)
                Spacer()
                StatusBadge(status: task.status)
            }

            Text(task.title)
                .font(.headline)
                .foregroundStyle(task.status == .completed ? .secondary : .primary)
                .strikethrough(task.status == .completed)

            if !task.description.isEmpty {
                Text(task.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            if let dueDate = task.dueDate {
                DueDateLabel(date: dueDate)
            }

            if !task.tags.isEmpty {
                TagsRow(tags: task.tags)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Status Summary Bar
struct StatusSummaryBar: View {
    let counts: [TodoTask.Status: Int]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(TodoTask.Status.allCases, id: \.self) { status in
                    VStack(spacing: 2) {
                        Text("\(counts[status] ?? 0)")
                            .font(.title3.bold())
                        Text(status.displayName)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(minWidth: 64)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView(
            "No tasks found",
            systemImage: "checklist",
            description: Text("Create your first task or adjust your filters.")
        )
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    let retry: () async -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.red)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Try again") {
                Task { await retry() }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    TaskListView(
        viewModel: TaskListViewModel(
            repository: TaskRepository(
                networkService: MockNetworkService(),
                localStore: MockLocalStore()
            )
        )
    )
}

