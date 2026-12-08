import Observation

/// Owns the navigation path of one tab. Screens report what happened and the coordinator decides where to go.
@Observable
final class TabCoordinator {
    var path: [AppRoute] = []

    func showDetail(of character: RMCharacter) {
        path.append(.characterDetail(character))
    }
}
