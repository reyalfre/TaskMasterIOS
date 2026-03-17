# TaskMasterApp (iOS)

TaskMasterApp is a simple **SwiftUI** task manager that lets you **create, browse, search, filter, and update tasks**.

## Features

- **Task list** with priority + status badges
- **Search** by title, description, and tags
- **Filters** by status and priority
- **Create tasks** with optional due date
- **Task detail** screen to review metadata, change status, cancel, or delete
- **Swipe actions**: mark as done / delete from the list
- **Local persistence** using `UserDefaults` (JSON)
- **Offline-first behavior**: if the backend is unreachable, the app falls back to local data / mock tasks so you can keep using it

## Tech stack

- **Language**: Swift
- **UI**: SwiftUI
- **Architecture**: MVVM + Repository pattern
- **Async**: `async/await` + Combine (for debounced search/filtering)
- **Networking**: `URLSession`
- **Storage**: `UserDefaults` (encoded with `Codable`)

## Project structure

Source code lives in `TaskMasterApp/TaskMasterApp/`:

- **`App/`**: app entry point (`TaskMasterApp.swift`)
- **`Models/`**: data models (`TodoTask`)
- **`Views/`**: SwiftUI screens (list/detail/create/filter)
- **`ViewModels/`**: view models (`TaskListViewModel`)
- **`Repositories/`**: repository layer (`TaskRepository`)
- **`Services/`**: networking (`NetworkService`, `TaskEndpoint`)
- **`Stores/`**: local persistence (`LocalTaskStore`)
- **`Components/`**: reusable UI components (badges, tags, etc.)

## How it works (high level)

- The UI is driven by `TaskListViewModel`, which exposes:
  - a `viewState` (`idle/loading/success/failure`)
  - `filteredTasks` based on search text and selected filters
- Data operations go through `TaskRepository`:
  - It loads from `LocalTaskStore` first.
  - If empty, it tries the network (`NetworkService`).
  - If the backend host can’t be reached, it falls back to mock tasks and persists them locally.

## Requirements

- macOS with **Xcode** installed
- iOS Simulator (or a real device)

## Run locally

1. Open `TaskMasterApp/TaskMasterApp.xcodeproj` in Xcode
2. Select the **TaskMasterApp** scheme
3. Run (`⌘R`) on a simulator or device

## Notes

- The backend base URL in `TaskEndpoint` is currently a placeholder (`https://api.taskmaster.io/v1`). The app is designed to remain usable even when that server doesn’t exist by using local storage and fallback mock data.

