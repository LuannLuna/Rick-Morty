import SwiftUI

/// Navigation stack driven by a tab coordinator. It is the only place that knows the destinations.
struct CoordinatorView<Root: View>: View {
    @Bindable var coordinator: TabCoordinator
    let favorites: FavoritesStore
    @ViewBuilder let root: Root

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            root
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .characterDetail(let character):
                        CharacterDetailView(character: character, favorites: favorites)
                    }
                }
        }
    }
}
