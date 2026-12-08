import SwiftUI

/// Main app tabs, in display order.
enum AppTab: CaseIterable {
    case characters
    case favorites

    var title: LocalizedStringResource {
        switch self {
        case .characters: .tabCharacters
        case .favorites: .tabFavorites
        }
    }

    var systemImage: String {
        switch self {
        case .characters: "person.3"
        case .favorites: "heart"
        }
    }
}
