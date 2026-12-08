/// Source of character data used by the features.
nonisolated protocol CharacterRepository: Sendable {
    /// Returns a page (starting at 1), optionally filtered by name.
    /// A search without matches returns an empty page.
    func characters(page: Int, name: String?, status: CharacterStatus?) async throws(CharacterError) -> CharacterPage

    func character(id: Int) async throws(CharacterError) -> RMCharacter
}

nonisolated enum CharacterError: Error, Equatable {
    case offline
    case notFound
    case server(statusCode: Int)
    case invalidResponse
    case cancelled
}
