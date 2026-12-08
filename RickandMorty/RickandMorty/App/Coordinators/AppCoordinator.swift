/// Composes the screens and keeps one coordinator per tab.
final class AppCoordinator {
    let characters = TabCoordinator()
    let favorites = TabCoordinator()
    let listViewModel: CharacterListViewModel
    let favoritesStore: FavoritesStore

    init(dependencies: AppDependencies) {
        listViewModel = CharacterListViewModel(repository: dependencies.repository, cache: dependencies.listCache)
        favoritesStore = FavoritesStore(repository: dependencies.favorites)
    }

    func coordinator(for tab: AppTab) -> TabCoordinator {
        switch tab {
        case .characters: characters
        case .favorites: favorites
        }
    }
}
