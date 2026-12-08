/// Local storage of the favorite characters.
protocol FavoritesRepository {
    /// Oldest favorite first.
    func favorites() throws -> [RMCharacter]
    func add(_ character: RMCharacter) throws
    func remove(id: Int) throws
}
