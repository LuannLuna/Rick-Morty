import Foundation
import OSLog

/// Minimal GET client for the Rick and Morty REST API.
nonisolated struct APIClient: Sendable {
    private static let logger = Logger(subsystem: "com.luannluna.RickandMorty", category: "network")

    /// Production API address.
    static var productionURL: URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "rickandmortyapi.com"
        components.path = "/api"
        return components.url ?? URL(filePath: "/")
    }

    let baseURL: URL
    let session: URLSession

    init(
        baseURL: URL = APIClient.productionURL,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }

    /// Fetches and decodes a resource, off the caller's actor.
    /// The local HTTP cache is ignored so that retry and refresh get fresh data.
    @concurrent
    func get<Response: Decodable & Sendable>(
        _ path: String,
        query: [URLQueryItem] = []
    ) async throws(CharacterError) -> Response {
        var url = baseURL.appending(path: path)
        if !query.isEmpty {
            url.append(queryItems: query)
        }
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw Self.map(error)
        }

        guard let statusCode = (response as? HTTPURLResponse)?.statusCode else {
            throw .invalidResponse
        }
        switch statusCode {
        case 200..<300: break
        case 404: throw .notFound
        default:
            Self.logger.error("Request failed with status \(statusCode)")
            throw .server(statusCode: statusCode)
        }

        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            Self.logger.error("Decoding failed: \(String(describing: error))")
            throw .invalidResponse
        }
    }

    private static func map(_ error: any Error) -> CharacterError {
        if error is CancellationError { return .cancelled }
        if (error as? URLError)?.code == .cancelled { return .cancelled }
        logger.error("Transport failed: \(error.localizedDescription)")
        return .offline
    }
}
