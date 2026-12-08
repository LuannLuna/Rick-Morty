import Observation
import os

/// ViewModel of the favorites, shared by the detail screen and the favorites tab.
@Observable
final class FavoritesStore {
    private(set) var characters: [RMCharacter] = []
    private(set) var loadFailed = false
    var saveFailed = false

    private let repository: any FavoritesRepository
    private let logger = Logger(subsystem: "com.luannluna.RickandMorty", category: "favorites")

    init(repository: any FavoritesRepository) {
        self.repository = repository
        load()
    }

    func load() {
        do {
            characters = try repository.favorites()
            loadFailed = false
        } catch {
            logger.error("Could not read favorites: \(error)")
            loadFailed = true
        }
    }

    func isFavorite(_ character: RMCharacter) -> Bool {
        characters.contains { $0.id == character.id }
    }

    func toggle(_ character: RMCharacter) {
        if isFavorite(character) {
            remove(character)
        } else {
            save { try repository.add(character) }
        }
    }

    func remove(_ character: RMCharacter) {
        save { try repository.remove(id: character.id) }
    }

    private func save(_ change: () throws -> Void) {
        do {
            try change()
            load()
        } catch {
            logger.error("Could not save favorites: \(error)")
            saveFailed = true
        }
    }
}
