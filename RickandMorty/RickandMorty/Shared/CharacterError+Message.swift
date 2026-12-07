import SwiftUI

/// User-facing text for each error.
extension CharacterError {
    var title: LocalizedStringResource {
        self == .offline ? "Sem conexão" : "Não foi possível carregar"
    }

    var message: LocalizedStringResource {
        self == .offline
            ? "Verifique sua internet e tente de novo."
            : "O servidor não respondeu como esperado. Tente novamente em instantes."
    }

    var systemImage: String {
        self == .offline ? "wifi.slash" : "exclamationmark.triangle"
    }
}
