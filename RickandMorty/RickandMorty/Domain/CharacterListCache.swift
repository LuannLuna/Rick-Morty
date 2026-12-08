/// Keeps the last loaded list, to be shown when there is no connection.
nonisolated protocol CharacterListCache: Sendable {
    func save(_ characters: [RMCharacter]) async

    /// Empty when nothing was saved.
    func load() async -> [RMCharacter]
}
