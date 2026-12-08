import Foundation
import Synchronization
import Testing
@testable import RickandMorty

@Suite(.serialized)
struct RemoteCharacterRepositoryTests {
    private func makeSUT(_ handler: @escaping StubURLProtocol.Handler) -> RemoteCharacterRepository {
        RemoteCharacterRepository(client: APIClient(
            session: StubURLProtocol.session(handler),
            retryDelays: [.zero, .zero]
        ))
    }

    @Test func decodesPageAndNextPageNumber() async throws {
        let body = Fixtures.page(next: "\"https://rickandmortyapi.com/api/character?page=2&name=rick\"")
        let sut = makeSUT { _ in (200, body) }

        let page = try await sut.characters(page: 1, name: "rick", status: nil)

        #expect(page.nextPage == 2)
        let rick = try #require(page.characters.first)
        #expect(rick.name == "Rick Sanchez")
        #expect(rick.status == .alive)
        #expect(rick.gender == .male)
        #expect(rick.type == nil)
        #expect(rick.originName == "Earth (C-137)")
        #expect(rick.episodeCount == 2)
    }

    @Test func lastPageHasNoNextPage() async throws {
        let body = Fixtures.page(next: "null")
        let sut = makeSUT { _ in (200, body) }

        let page = try await sut.characters(page: 42, name: nil, status: nil)

        #expect(page.nextPage == nil)
    }

    @Test func sendsPageAndNameIgnoringLocalCache() async throws {
        let body = Fixtures.page(next: "null")
        let sut = makeSUT { request in
            let url = request.url?.absoluteString
            let isExpected = url == "https://rickandmortyapi.com/api/character?page=3&name=rick%20s"
                && request.cachePolicy == .reloadIgnoringLocalCacheData
            return (isExpected ? 200 : 500, body)
        }

        _ = try await sut.characters(page: 3, name: "rick s", status: nil)
    }

    @Test func sendsStatusFilter() async throws {
        let body = Fixtures.page(next: "null")
        let sut = makeSUT { request in
            let isExpected = request.url?.query() == "page=1&status=dead"
            return (isExpected ? 200 : 500, body)
        }

        _ = try await sut.characters(page: 1, name: nil, status: .dead)
    }

    @Test func searchWithoutMatchesReturnsEmptyPage() async throws {
        let sut = makeSUT { _ in (404, #"{"error":"There is nothing here"}"#) }

        let page = try await sut.characters(page: 1, name: "zzz", status: nil)

        #expect(page == CharacterPage(characters: [], nextPage: nil))
    }

    @Test func decodesSingleCharacter() async throws {
        let body = Fixtures.rick
        let sut = makeSUT { _ in (200, body) }

        let character = try await sut.character(id: 1)

        #expect(character.id == 1)
    }

    @Test func unknownPlacesBecomeNil() async throws {
        let body = Fixtures.rick
            .replacing("Earth (C-137)", with: "unknown")
            .replacing("Citadel of Ricks", with: "unknown")
        let sut = makeSUT { _ in (200, body) }

        let character = try await sut.character(id: 1)

        #expect(character.originName == nil)
        #expect(character.locationName == nil)
    }

    @Test func missingCharacterThrowsNotFound() async {
        let sut = makeSUT { _ in (404, "{}") }

        await #expect(throws: CharacterError.notFound) {
            try await sut.character(id: 9999)
        }
    }

    @Test func serverFailureThrowsStatusCode() async {
        let sut = makeSUT { _ in (500, "") }

        await #expect(throws: CharacterError.server(statusCode: 500)) {
            try await sut.characters(page: 1, name: nil, status: nil)
        }
    }

    @Test func rateLimitedRequestIsRetried() async throws {
        let attempts = Counter()
        let body = Fixtures.page(next: "null")
        let sut = makeSUT { _ in attempts.next() < 3 ? (429, "") : (200, body) }

        let page = try await sut.characters(page: 1, name: nil, status: nil)

        #expect(page.characters.count == 1)
        #expect(attempts.value == 3)
    }

    @Test func persistentRateLimitThrowsAfterAllAttempts() async {
        let attempts = Counter()
        let sut = makeSUT { _ in
            _ = attempts.next()
            return (429, "")
        }

        await #expect(throws: CharacterError.server(statusCode: 429)) {
            try await sut.characters(page: 1, name: nil, status: nil)
        }
        #expect(attempts.value == 3)
    }

    @Test func malformedBodyThrowsInvalidResponse() async {
        let sut = makeSUT { _ in (200, "not json") }

        await #expect(throws: CharacterError.invalidResponse) {
            try await sut.characters(page: 1, name: nil, status: nil)
        }
    }

    @Test(arguments: [
        (URLError.Code.notConnectedToInternet, CharacterError.offline),
        (URLError.Code.cancelled, CharacterError.cancelled),
    ])
    func mapsTransportFailures(code: URLError.Code, expected: CharacterError) async {
        let sut = makeSUT { _ in throw URLError(code) }

        await #expect(throws: expected) {
            try await sut.characters(page: 1, name: nil, status: nil)
        }
    }
}

private nonisolated final class Counter: Sendable {
    private let count = Mutex(0)

    var value: Int { count.withLock { $0 } }

    func next() -> Int {
        count.withLock {
            $0 += 1
            return $0
        }
    }
}

private enum Fixtures {
    static let rick = """
    {"id":1,"name":"Rick Sanchez","status":"Alive","species":"Human","type":"","gender":"Male",
    "origin":{"name":"Earth (C-137)","url":""},"location":{"name":"Citadel of Ricks","url":""},
    "image":"https://rickandmortyapi.com/api/character/avatar/1.jpeg","episode":["e1","e2"]}
    """

    static func page(next: String) -> String {
        """
        {"info":{"count":1,"pages":1,"next":\(next),"prev":null},"results":[\(rick)]}
        """
    }
}
