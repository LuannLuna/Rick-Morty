import SwiftUI

/// User-facing text for each error.
extension CharacterError {
    var title: LocalizedStringResource {
        self == .offline ? .errorOfflineTitle : .errorGenericTitle
    }

    var message: LocalizedStringResource {
        self == .offline
            ? .errorOfflineMessage
            : .errorGenericMessage
    }

    var systemImage: String {
        self == .offline ? "wifi.slash" : "exclamationmark.triangle"
    }
}
