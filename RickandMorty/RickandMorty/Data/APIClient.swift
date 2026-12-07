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
    /// Waits before each new attempt of a rate-limited request. Its size limits the attempts.
    let retryDelays: [Duration]

    private static let maxServerDelay: Duration = .seconds(30)

    init(
        baseURL: URL = APIClient.productionURL,
        session: URLSession = .shared,
        retryDelays: [Duration] = [.seconds(2), .seconds(4), .seconds(8), .seconds(16)]
    ) {
        self.baseURL = baseURL
        self.session = session
        self.retryDelays = retryDelays
    }

    /// Fetches and decodes a resource, off the caller's actor.
    /// The local HTTP cache is ignored so that retry and refresh get fresh data.
    /// Rate-limited requests (429) are retried before an error is thrown.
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

        var (data, response) = try await send(request)
        for delay in retryDelays where response.statusCode == 429 {
            Self.logger.notice("Rate limited, trying again")
            try await wait(max(delay, Self.serverDelay(of: response)))
            (data, response) = try await send(request)
        }

        let statusCode = response.statusCode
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

    private func send(_ request: URLRequest) async throws(CharacterError) -> (Data, HTTPURLResponse) {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw Self.map(error)
        }
        guard let httpResponse = response as? HTTPURLResponse else {
            throw .invalidResponse
        }
        return (data, httpResponse)
    }

    private func wait(_ delay: Duration) async throws(CharacterError) {
        do {
            try await Task.sleep(for: delay)
        } catch {
            throw .cancelled
        }
    }

    /// Delay asked by the `Retry-After` header, in seconds, up to a limit.
    private static func serverDelay(of response: HTTPURLResponse) -> Duration {
        let seconds = response.value(forHTTPHeaderField: "Retry-After").flatMap(Int.init) ?? 0
        return min(.seconds(seconds), maxServerDelay)
    }

    private static func map(_ error: any Error) -> CharacterError {
        if error is CancellationError { return .cancelled }
        if (error as? URLError)?.code == .cancelled { return .cancelled }
        logger.error("Transport failed: \(error.localizedDescription)")
        return .offline
    }
}
