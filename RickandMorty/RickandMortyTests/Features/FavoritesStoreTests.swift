import Testing
@testable import RickandMorty

struct FavoritesStoreTests {
    @Test func toggleAddsAndRemoves() {
        let sut = FavoritesStore(repository: MemoryFavoritesRepository())

        sut.toggle(.stub(id: 1))
        #expect(sut.isFavorite(.stub(id: 1)))

        sut.toggle(.stub(id: 1))
        #expect(sut.characters.isEmpty)
    }

    @Test func loadsSavedFavoritesOnStart() {
        let repository = MemoryFavoritesRepository()
        repository.saved = [.stub(id: 3)]

        let sut = FavoritesStore(repository: repository)

        #expect(sut.characters == [.stub(id: 3)])
    }

    @Test func reportsStorageFailures() {
        let sut = FavoritesStore(repository: UnavailableFavoritesRepository())
        #expect(sut.loadFailed)

        sut.toggle(.stub(id: 1))

        #expect(sut.saveFailed)
        #expect(sut.characters.isEmpty)
    }
}

private final class MemoryFavoritesRepository: FavoritesRepository {
    var saved: [RMCharacter] = []

    func favorites() throws -> [RMCharacter] { saved }
    func add(_ character: RMCharacter) throws { saved.append(character) }
    func remove(id: Int) throws { saved.removeAll { $0.id == id } }
}
