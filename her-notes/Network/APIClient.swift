//
//  APIClient.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

// MARK: - API Error
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int, message: String?)
    case decodingError(Error)
    case encodingError(Error)
    case networkError(Error)
    case missingAPIKey
    case rateLimited(retryAfter: TimeInterval?)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let statusCode, let message):
            return "HTTP Error \(statusCode): \(message ?? "Unknown error")"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .encodingError(let error):
            return "Failed to encode request: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .missingAPIKey:
            return "API key not configured"
        case .rateLimited(let retryAfter):
            if let retryAfter = retryAfter {
                return "Rate limited. Retry after \(Int(retryAfter)) seconds"
            }
            return "Rate limited. Please try again later"
        }
    }
}

// MARK: - HTTP Method
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

// MARK: - API Client
@MainActor
final class APIClient {
    static let shared = APIClient()

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 60
        configuration.timeoutIntervalForResource = 300
        self.session = URLSession(configuration: configuration)

        self.decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        self.encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
    }

    // MARK: - Request Methods

    func request<T: Decodable>(
        url: URL,
        method: HTTPMethod = .get,
        headers: [String: String]? = nil,
        body: Data? = nil
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body

        // Set headers
        if let headers = headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }

        // Add default headers
        if body != nil && request.value(forHTTPHeaderField: "Content-Type") == nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            // Handle HTTP errors
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = try? JSONDecoder().decode([String: String].self, from: data)

                if httpResponse.statusCode == 429 {
                    let retryAfter = httpResponse.value(forHTTPHeaderField: "Retry-After")
                    let retryAfterSeconds = retryAfter.flatMap(TimeInterval.init)
                    throw APIError.rateLimited(retryAfter: retryAfterSeconds)
                }

                throw APIError.httpError(
                    statusCode: httpResponse.statusCode,
                    message: errorMessage?["error"] ?? errorMessage?["message"]
                )
            }

            // Decode response
            do {
                let decoded = try decoder.decode(T.self, from: data)
                return decoded
            } catch {
                // Print raw response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    print("🔴 Failed to decode response. Raw response:")
                    print(responseString.prefix(500)) // Print first 500 chars
                }
                print("🔴 Decoding error: \(error)")
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    func requestWithEncodableBody<T: Decodable, U: Encodable>(
        url: URL,
        method: HTTPMethod = .post,
        headers: [String: String]? = nil,
        body: U
    ) async throws -> T {
        do {
            let bodyData = try encoder.encode(body)
            return try await request(url: url, method: method, headers: headers, body: bodyData)
        } catch {
            throw APIError.encodingError(error)
        }
    }

    // MARK: - Multipart Form Data

    func uploadMultipartFormData<T: Decodable>(
        url: URL,
        method: HTTPMethod = .post,
        headers: [String: String]? = nil,
        fileData: Data,
        fileName: String,
        fileFieldName: String,
        mimeType: String,
        additionalFields: [String: String] = [:]
    ) async throws -> T {
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        // Set additional headers
        if let headers = headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }

        // Create multipart body
        var body = Data()

        // Add additional fields
        for (key, value) in additionalFields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        // Add file data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"\(fileFieldName)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = try? JSONDecoder().decode([String: String].self, from: data)

                if httpResponse.statusCode == 429 {
                    let retryAfter = httpResponse.value(forHTTPHeaderField: "Retry-After")
                    let retryAfterSeconds = retryAfter.flatMap(TimeInterval.init)
                    throw APIError.rateLimited(retryAfter: retryAfterSeconds)
                }

                throw APIError.httpError(
                    statusCode: httpResponse.statusCode,
                    message: errorMessage?["error"] ?? errorMessage?["message"]
                )
            }

            do {
                let decoded = try decoder.decode(T.self, from: data)
                return decoded
            } catch {
                // Print raw response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    print("🔴 Failed to decode response. Raw response:")
                    print(responseString.prefix(500)) // Print first 500 chars
                }
                print("🔴 Decoding error: \(error)")
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
}
