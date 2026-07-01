import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case httpError(Int)
    case decodingError(Error)
    case unauthorized
    case rateLimited
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .unauthorized:        return "Session expired. Please sign in again."
        case .rateLimited:         return "Too many requests. Will retry shortly."
        case .httpError(403):      return "Calendar access denied — open Settings and sign in again to grant calendar permission."
        case .httpError(let code): return "Server error \(code)."
        case .decodingError:       return "Unexpected server response."
        case .networkError:        return "Network unavailable."
        case .invalidURL:          return "Invalid URL."
        }
    }
}

class APIClient {
    static let shared = APIClient()

    private let session: URLSession = {
        let c = URLSessionConfiguration.default
        c.timeoutIntervalForRequest  = 15
        c.timeoutIntervalForResource = 30
        return URLSession(configuration: c)
    }()

    func request<T: Decodable>(
        url: URL,
        method: String = "GET",
        headers: [String: String] = [:],
        body: Data? = nil
    ) async throws -> T {
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.timeoutInterval = 15
        headers.forEach { req.setValue($1, forHTTPHeaderField: $0) }
        req.httpBody = body

        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.networkError(URLError(.badServerResponse))
            }
            switch http.statusCode {
            case 200...299:
                do    { return try JSONDecoder().decode(T.self, from: data) }
                catch { throw APIError.decodingError(error) }
            case 401: throw APIError.unauthorized
            case 429: throw APIError.rateLimited
            default:  throw APIError.httpError(http.statusCode)
            }
        } catch let e as APIError { throw e }
        catch { throw APIError.networkError(error) }
    }

    func authenticatedRequest<T: Decodable>(url: URL) async throws -> T {
        let token = try await GoogleAuthService.shared.validAccessToken()
        do {
            return try await request(url: url, headers: ["Authorization": "Bearer \(token)"])
        } catch APIError.unauthorized {
            let newToken = try await GoogleAuthService.shared.forceRefreshToken()
            return try await request(url: url, headers: ["Authorization": "Bearer \(newToken)"])
        }
    }
}
