import SwiftUI

@main
struct RickAndMortyApp: App {
    private let dependencies: AppDependencies
    @State private var favorites: FavoritesStore

    init() {
        let dependencies = AppDependencies.make()
        self.dependencies = dependencies
        _favorites = State(initialValue: FavoritesStore(repository: dependencies.favorites))
    }

    var body: some Scene {
        WindowGroup {
            RootView(repository: dependencies.repository, listCache: dependencies.listCache, favorites: favorites)
                .asyncImageURLSession(.images)
        }
    }
}
