import SwiftUI

struct CharacterRow: View {
    let character: RMCharacter

    var body: some View {
        HStack(spacing: 12) {
            CharacterImage(url: character.imageURL, size: 56)
            Text(character.name)
                .font(.headline)
        }
        .accessibilityElement(children: .combine)
    }
}
