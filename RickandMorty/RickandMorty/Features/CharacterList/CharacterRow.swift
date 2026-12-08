import SwiftUI

struct CharacterRow: View {
    let character: RMCharacter
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // With the largest text sizes the name needs the full width of the row.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            CharacterImage(url: character.imageURL, size: 56)
            Text(character.name)
                .font(.headline)
        }
        .accessibilityElement(children: .combine)
    }
}
