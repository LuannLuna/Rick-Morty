import SwiftUI

struct FavoritesView: View {
    let favorites: FavoritesStore

    var body: some View {
        if favorites.loadFailed {
            ContentUnavailableView {
                Label {
                    Text(.favoritesLoadFailed)
                } icon: {
                    Image(systemName: "exclamationmark.triangle")
                }
            } actions: {
                Button(.commonRetry) { favorites.load() }
                    .buttonStyle(.borderedProminent)
            }
        } else if favorites.characters.isEmpty {
            ContentUnavailableView {
                Label {
                    Text(.favoritesEmptyTitle)
                } icon: {
                    Image(systemName: "heart")
                        .accessibilityHidden(true)
                }
            } description: {
                Text(.favoritesEmptyMessage)
            }
            // VoiceOver reads the title and the message together.
            .accessibilityElement(children: .combine)
        } else {
            List {
                ForEach(favorites.characters) { character in
                    NavigationLink(value: character) {
                        CharacterRow(character: character)
                    }
                    .swipeActions {
                        Button(.favoritesRemove, systemImage: "heart.slash", role: .destructive) {
                            favorites.remove(character)
                        }
                    }
                }
            }
            .listStyle(.plain)
        }
    }
}
