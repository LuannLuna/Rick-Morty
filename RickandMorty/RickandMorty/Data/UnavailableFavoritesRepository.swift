/// Used when the database cannot be opened, so the screens show an error instead of crashing.
struct UnavailableFavoritesRepository: FavoritesRepository {
    struct Unavailable: Error {}

    func favorites() throws -> [RMCharacter] { throw Unavailable() }
    func add(_ character: RMCharacter) throws { throw Unavailable() }
    func remove(id: Int) throws { throw Unavailable() }
}
