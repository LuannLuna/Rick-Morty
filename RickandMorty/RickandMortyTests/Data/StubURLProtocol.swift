import Foundation
import Synchronization

/// Answers every request of a stubbed session without touching the network.
/// The handler is shared, so suites that use it must be serialized.
nonisolated final class StubURLProtocol: URLProtocol {
    typealias Handler = @Sendable (URLRequest) throws -> (statusCode: Int, body: String)

    private static let handler = Mutex<Handler?>(nil)

    static func session(_ newHandler: @escaping Handler) -> URLSession {
        handler.withLock { $0 = newHandler }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        do {
            guard
                let handler = Self.handler.withLock({ $0 }),
                let url = request.url
            else { throw URLError(.unknown) }
            let (statusCode, body) = try handler(request)
            guard let response = HTTPURLResponse(
                url: url, statusCode: statusCode, httpVersion: nil, headerFields: nil
            ) else { throw URLError(.badServerResponse) }
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(body.utf8))
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
}
