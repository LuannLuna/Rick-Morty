import SwiftUI

/// Root screen with one navigation stack per tab.
struct RootView: View {
    let repository: any CharacterRepository
    let listCache: any CharacterListCache
    @Bindable var favorites: FavoritesStore

    var body: some View {
        TabView {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Tab {
                    NavigationStack {
                        content(for: tab)
                            .navigationTitle(Text(tab.title))
                            .navigationDestination(for: RMCharacter.self) { character in
                                CharacterDetailView(character: character, favorites: favorites)
                            }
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
            CharacterListView(viewModel: CharacterListViewModel(repository: repository, cache: listCache))
        case .favorites:
            FavoritesView(favorites: favorites)
        }
    }
}

#Preview {
    RootView(
        repository: RemoteCharacterRepository(),
        listCache: FileCharacterListCache(),
        favorites: FavoritesStore(repository: UnavailableFavoritesRepository())
    )
}
