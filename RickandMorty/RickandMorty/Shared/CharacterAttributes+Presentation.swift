import SwiftUI

/// User-facing text and icon for each status.
extension CharacterStatus {
    var title: LocalizedStringResource {
        switch self {
        case .alive: .characterStatusAlive
        case .dead: .characterStatusDead
        case .unknown: .characterStatusUnknown
        }
    }

    var systemImage: String {
        switch self {
        case .alive: "heart.fill"
        case .dead: "xmark.circle.fill"
        case .unknown: "questionmark.circle.fill"
        }
    }
}

/// User-facing text for each gender.
extension CharacterGender {
    var title: LocalizedStringResource {
        switch self {
        case .female: .characterGenderFemale
        case .male: .characterGenderMale
        case .genderless: .characterGenderGenderless
        case .unknown: .characterGenderUnknown
        }
    }
}
