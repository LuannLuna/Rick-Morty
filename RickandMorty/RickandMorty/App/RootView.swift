import SwiftUI

/// Root screen with one navigation stack per tab.
struct RootView: View {
    let repository: any CharacterRepository

    var body: some View {
        TabView {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Tab {
                    NavigationStack {
                        content(for: tab)
                            .navigationTitle(Text(tab.title))
                            .navigationDestination(for: RMCharacter.self) { character in
                                CharacterDetailView(character: character)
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
    }

    @ViewBuilder
    private func content(for tab: AppTab) -> some View {
        switch tab {
        case .characters:
            CharacterListView(viewModel: CharacterListViewModel(repository: repository))
        case .favorites:
            ContentUnavailableView(.favoritesUnderConstruction, systemImage: tab.systemImage)
        }
    }
}

#Preview {
    RootView(repository: RemoteCharacterRepository())
}
