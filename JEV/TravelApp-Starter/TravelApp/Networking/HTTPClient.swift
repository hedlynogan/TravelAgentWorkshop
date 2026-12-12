//
//  ContentView.swift
//  Learn
//
//  Created by Mohammad Azam on 5/27/26.
//

import SwiftUI

enum HTTPMethod {
    case get
    case post(Data)
    case delete
    case put
    
    var rawValue: String {
        switch self {
        case .get:
            "GET"
        case .post:
            "POST"
        case .delete:
            "DELETE"
        case .put:
            "PUT"
        }
    }
    
    var body: Data? {
        switch self {
        case .post(let data):
            data
        default:
            nil
        }
    }
}

nonisolated struct Resource<T: Decodable> {
    let url: URL
    var headers: [String: String] = [: ]
    var method: HTTPMethod = .get
    let responseType: T.Type
}

enum NetworkError: Error {
    case badRequest(Data)
    case unauthorized
    case invalidResponse
    case decodingFailed(Error)
}

nonisolated struct ValidationErrorResponse: Decodable {
    let errors: [FieldValidationError]
}

nonisolated struct FieldValidationError: Decodable {
    let type: String
    let value: String?
    let msg: String
    let path: String
    let location: String
}

extension NetworkError: LocalizedError {

    var errorDescription: String? {
        switch self {
        case .badRequest(let data):
            
            guard let response = try? JSONDecoder().decode(
                ValidationErrorResponse.self,
                from: data
            ) else {
                return "Invalid request."
            }

            return response.errors.map { error in
                "\(error.type): \(error.path) - \(error.msg) \(error.value ?? "")"
            }.joined(separator: "\n")
            

        case .unauthorized:
            return "Unauthorized."

        case .invalidResponse:
            return "Invalid server response."

        case .decodingFailed(let error):
            return error.localizedDescription
        }
    }
}

struct HTTPClient {
    
    private let session: URLSession
    private let defaultHeaders: [String: String]
    
    init(session: URLSession = .shared, defaultHeaders: [String : String] = ["Content-Type": "application/json"]) {
        self.session = session
        self.defaultHeaders = defaultHeaders
    }
    
    func fetch<T>(resource: Resource<T>) async throws -> T {
        
        var request = URLRequest(url: resource.url)
        request.httpMethod = resource.method.rawValue
        request.allHTTPHeaderFields = defaultHeaders.merging(resource.headers) { _, new in new }
        request.httpBody = resource.method.body
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            do {
                print(String(data: data, encoding: .utf8) ?? "Invalid JSON")
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                return try decoder.decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingFailed(error)
            }
        case 401:
            throw NetworkError.unauthorized
        case 400:
            throw NetworkError.badRequest(data)
        default:
            throw NetworkError.invalidResponse
        }
    }
}
