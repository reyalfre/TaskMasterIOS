//
//  Networkservice.swift
//  TaskMasterApp
//
//  Created by Equipo 8 on 13/3/26.
//

import Foundation

// MARK: - Protocol
protocol NetworkServiceProtocol {
    @discardableResult
    func request<T: Decodable, E: EndpointDescriptor>(_ endpoint: E) async throws -> T
}

// MARK: - Endpoint Descriptor
protocol EndpointDescriptor {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Encodable? { get }
}

enum HTTPMethod: String {
    case GET, POST, PUT, PATCH, DELETE
}

// MARK: - Task Endpoints
enum TaskEndpoint: EndpointDescriptor {
    case list
    case create(TodoTask)
    case update(TodoTask)
    case delete(UUID)

    var baseURL: URL { URL(string: "https://api.taskmaster.io/v1")! }

    var path: String {
        switch self {
        case .list:           return "/tasks"
        case .create:         return "/tasks"
        case .update(let t):  return "/tasks/\(t.id.uuidString)"
        case .delete(let id): return "/tasks/\(id.uuidString)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .list:   return .GET
        case .create: return .POST
        case .update: return .PUT
        case .delete: return .DELETE
        }
    }

    var headers: [String: String] {
        ["Content-Type": "application/json", "Accept": "application/json"]
    }

    var body: Encodable? {
        switch self {
        case .create(let task), .update(let task): return task
        default: return nil
        }
    }
}

// MARK: - Network Errors
enum NetworkError: LocalizedError {
    case invalidURL
    case decodingFailed(Error)
    case serverError(Int)
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:            return "Invalid URL."
        case .decodingFailed(let e): return "Decoding failed: \(e.localizedDescription)"
        case .serverError(let code): return "Server error: \(code)"
        case .noData:                return "No data received."
        }
    }
}

// MARK: - Concrete Implementation
final class NetworkService: NetworkServiceProtocol {

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func request<T: Decodable, E: EndpointDescriptor>(_ endpoint: E) async throws -> T {
        var urlRequest = URLRequest(url: endpoint.baseURL.appendingPathComponent(endpoint.path))
        urlRequest.httpMethod = endpoint.method.rawValue
        endpoint.headers.forEach { urlRequest.setValue($1, forHTTPHeaderField: $0) }

        if let body = endpoint.body {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            urlRequest.httpBody = try encoder.encode(body)
        }

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.noData
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
}

// MARK: - Mock (for previews)
final class MockNetworkService: NetworkServiceProtocol {
    var stubbedTasks: [TodoTask] = TodoTask.mockTasks

    func request<T: Decodable, E: EndpointDescriptor>(_ endpoint: E) async throws -> T {
        try await Task.sleep(nanoseconds: 300_000_000)
        if let tasks = stubbedTasks as? T { return tasks }
        if let task = stubbedTasks.first as? T { return task }
        throw NetworkError.noData
    }
}

