@testable import RickandMorty

/// Answers list requests with a scripted sequence.
actor FakeRepository: CharacterRepository {
    enum Answer: Sendable {
        case page([Int], next: Int?)
        case failure(CharacterError)
        /// Answers only after the gate is opened.
        case held(Gate, ids: [Int])
    }

    private var answers: [Answer]
    private(set) var requestedPages: [Int] = []
    private(set) var requestedNames: [String] = []
    private(set) var requestedStatuses: [CharacterStatus?] = []

    init(_ answers: [Answer]) {
        self.answers = answers
    }

    func characters(page: Int, name: String?, status: CharacterStatus?) async throws(CharacterError) -> CharacterPage {
        requestedPages.append(page)
        requestedNames.append(name ?? "")
        requestedStatuses.append(status)
        guard !answers.isEmpty else { throw .invalidResponse }
        switch answers.removeFirst() {
        case .page(let ids, let next):
            return CharacterPage(characters: ids.map { .stub(id: $0) }, nextPage: next)
        case .failure(let error):
            throw error
        case .held(let gate, let ids):
            await gate.pass()
            return CharacterPage(characters: ids.map { .stub(id: $0) }, nextPage: nil)
        }
    }

    func character(id: Int) async throws(CharacterError) -> RMCharacter {
        .stub(id: id)
    }
}

actor FakeListCache: CharacterListCache {
    private(set) var ids: [Int]

    init(ids: [Int] = []) {
        self.ids = ids
    }

    func save(_ characters: [RMCharacter]) {
        ids = characters.map(\.id)
    }

    func load() -> [RMCharacter] {
        ids.map { .stub(id: $0) }
    }
}

/// Lets a test pause a request and resume it later.
nonisolated final class Gate: Sendable {
    private let reached = AsyncStream.makeStream(of: Void.self)
    private let opened = AsyncStream.makeStream(of: Void.self)

    func pass() async {
        reached.continuation.yield()
        for await _ in opened.stream { break }
    }

    func waitUntilReached() async {
        for await _ in reached.stream { break }
    }

    func open() {
        opened.continuation.yield()
    }
}

nonisolated extension RMCharacter {
    static func stub(id: Int) -> RMCharacter {
        RMCharacter(
            id: id, name: "Character \(id)", status: .alive, species: "Human", type: nil,
            gender: .unknown, originName: "Earth", locationName: "Earth", imageURL: nil,
            episodeCount: 1
        )
    }
}
