import SwiftUI

/// List row that reports the tap instead of navigating by itself.
struct CharacterButton: View {
    let character: RMCharacter
    let action: (RMCharacter) -> Void

    var body: some View {
        Button {
            action(character)
        } label: {
            HStack {
                CharacterRow(character: character)
                Spacer()
                Image(systemName: "chevron.forward")
                    .font(.footnote.bold())
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(.primary)
    }
}
