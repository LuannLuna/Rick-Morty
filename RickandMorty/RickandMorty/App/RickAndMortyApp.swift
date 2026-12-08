import os
import SwiftData
import SwiftUI

@main
struct RickAndMortyApp: App {
    private let repository: any CharacterRepository = RemoteCharacterRepository()
    @State private var favorites = FavoritesStore(repository: makeFavoritesRepository())

    var body: some Scene {
        WindowGroup {
            RootView(repository: repository, favorites: favorites)
                .asyncImageURLSession(.images)
        }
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
