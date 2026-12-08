import SwiftUI

/// Shows the data the list already loaded, so there is no request and no loading state.
struct CharacterDetailView: View {
    let character: RMCharacter
    let favorites: FavoritesStore

    var body: some View {
        List {
            Section {
                CharacterImage(url: character.imageURL, size: 240)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
            }
            Section {
                row(.characterDetailStatus, value: status)
                row(.characterDetailSpecies, value: Text(character.species))
                if let type = character.type {
                    row(.characterDetailType, value: Text(type))
                }
                row(.characterDetailGender, value: Text(character.gender.title))
            }
            Section {
                row(.characterDetailOrigin, value: place(character.originName))
                row(.characterDetailLocation, value: place(character.locationName))
                row(.characterDetailEpisodes, value: Text(character.episodeCount, format: .number))
            }
        }
        .navigationTitle(character.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button(
                favorites.isFavorite(character) ? .favoritesRemove : .favoritesAdd,
                systemImage: favorites.isFavorite(character) ? "heart.fill" : "heart"
            ) {
                favorites.toggle(character)
            }
        }
    }

    private func row(_ label: LocalizedStringResource, value: some View) -> some View {
        LabeledContent {
            // The default secondary color falls short of the contrast audit.
            value.foregroundStyle(.primary)
        } label: {
            Text(label)
        }
        // VoiceOver reads the label and the value together.
        .accessibilityElement(children: .combine)
    }

    // A `Label` would take the list's icon column and stretch the row.
    private var status: some View {
        HStack(spacing: 6) {
            Image(systemName: character.status.systemImage)
                .accessibilityHidden(true)
            Text(character.status.title)
        }
    }

    private func place(_ name: String?) -> Text {
        name.map { Text($0) } ?? Text(.characterDetailUnknownPlace)
    }
}

#Preview {
    NavigationStack {
        CharacterDetailView(
            character: RMCharacter(
                id: 1,
                name: "Rick Sanchez",
                status: .alive,
                species: "Human",
                type: nil,
                gender: .male,
                originName: "Earth (C-137)",
                locationName: nil,
                imageURL: URL(string: "https://rickandmortyapi.com/api/character/avatar/1.jpeg"),
                episodeCount: 51
            ),
            favorites: FavoritesStore(repository: UnavailableFavoritesRepository())
        )
    }
}
