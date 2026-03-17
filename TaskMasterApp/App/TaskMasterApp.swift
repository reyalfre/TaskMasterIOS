//
//  TaskMasterAppApp.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//
/*
import SwiftUI

@main
struct TaskMasterAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
*/

import SwiftUI
 
@main
struct TaskMasterApp: App {
 
    // MARK: - Dependencies
    private let taskRepository: TaskRepositoryProtocol = TaskRepository(
        networkService: NetworkService(),
        localStore: LocalTaskStore()
    )
 
    var body: some Scene {
        WindowGroup {
            TaskListView(
                viewModel: TaskListViewModel(repository: taskRepository)
            )
        }
    }
}
 

