import Foundation

extension URLSession {
    /// Session used by `AsyncImage`, with room to keep more pictures cached.
    static let images: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(memoryCapacity: 20_000_000, diskCapacity: 200_000_000)
        return URLSession(configuration: configuration)
    }()
}
