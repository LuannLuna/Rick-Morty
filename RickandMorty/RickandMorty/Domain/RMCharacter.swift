import Foundation

/// A character from the series. Prefixed to avoid clashing with `Swift.Character`.
nonisolated struct RMCharacter: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let status: CharacterStatus
    let species: String
    /// Species subtype. `nil` when the API has none.
    let type: String?
    let gender: CharacterGender
    let originName: String
    let locationName: String
    let imageURL: URL?
    let episodeCount: Int
}

nonisolated enum CharacterStatus: Sendable {
    case alive
    case dead
    case unknown
}

nonisolated enum CharacterGender: Sendable {
    case female
    case male
    case genderless
    case unknown
}

/// One page of the character list.
nonisolated struct CharacterPage: Equatable, Sendable {
    let characters: [RMCharacter]
    /// `nil` on the last page.
    let nextPage: Int?
}
