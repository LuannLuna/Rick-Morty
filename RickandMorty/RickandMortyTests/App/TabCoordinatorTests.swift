import Testing
@testable import RickandMorty

@MainActor
struct TabCoordinatorTests {
    private let character = RMCharacter(
        id: 1, name: "Rick Sanchez", status: .alive, species: "Human", type: nil,
        gender: .male, originName: nil, locationName: nil, imageURL: nil, episodeCount: 1
    )

    @Test func showingDetailPushesTheRoute() {
        let coordinator = TabCoordinator()

        coordinator.showDetail(of: character)

        #expect(coordinator.path == [.characterDetail(character)])
    }

    @Test func eachTabHasItsOwnPath() {
        let app = AppCoordinator(dependencies: AppDependencies.make())

        app.coordinator(for: .characters).showDetail(of: character)

        #expect(app.coordinator(for: .favorites).path.isEmpty)
    }
}
