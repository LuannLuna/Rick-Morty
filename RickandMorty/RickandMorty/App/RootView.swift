import SwiftUI

/// Root screen with one coordinator per tab.
struct RootView: View {
    let coordinator: AppCoordinator

    var body: some View {
        @Bindable var favorites = coordinator.favoritesStore

        TabView {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Tab {
                    CoordinatorView(coordinator: coordinator.coordinator(for: tab), favorites: favorites) {
                        content(for: tab)
                            .navigationTitle(Text(tab.title))
                    }
                } label: {
                    Label {
                        Text(tab.title)
                    } icon: {
                        Image(systemName: tab.systemImage)
                    }
                }
            }
        }
        .alert(.favoritesSaveFailed, isPresented: $favorites.saveFailed) {
            Button(.commonOk, role: .cancel) {}
        }
    }

    @ViewBuilder
    private func content(for tab: AppTab) -> some View {
        switch tab {
        case .characters:
            CharacterListView(
                viewModel: coordinator.listViewModel,
                onSelect: coordinator.characters.showDetail
            )
        case .favorites:
            FavoritesView(
                favorites: coordinator.favoritesStore,
                onSelect: coordinator.favorites.showDetail
            )
        }
    }
}

#Preview {
    RootView(coordinator: AppCoordinator(dependencies: AppDependencies.make()))
}
