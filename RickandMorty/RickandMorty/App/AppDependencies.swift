import os
import SwiftData

/// Implementations the app runs with.
struct AppDependencies {
    let repository: any CharacterRepository
    let listCache: any CharacterListCache
    let favorites: any FavoritesRepository

    static func make() -> AppDependencies {
        #if DEBUG
        if let stubbed = uiTesting() { return stubbed }
        #endif
        return AppDependencies(
            repository: RemoteCharacterRepository(),
            listCache: FileCharacterListCache(),
            favorites: makeFavoritesRepository()
        )
    }

    private static func makeFavoritesRepository() -> any FavoritesRepository {
        do {
            return SwiftDataFavoritesRepository(container: try ModelContainer(for: FavoriteCharacter.self))
        } catch {
            Logger(subsystem: "com.luannluna.RickandMorty", category: "favorites")
                .error("Could not open the database: \(error)")
            return UnavailableFavoritesRepository()
        }
    }
}
