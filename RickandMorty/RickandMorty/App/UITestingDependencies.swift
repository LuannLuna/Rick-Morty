#if DEBUG
import SwiftData
import UIKit

extension AppDependencies {
    /// Fixed data for the UI tests, with no network and nothing kept between launches.
    /// Used only when the app is launched with `-ui-testing`.
    static func uiTesting() -> AppDependencies? {
        let process = ProcessInfo.processInfo
        guard process.arguments.contains("-ui-testing") else { return nil }
        let scenario = process.environment["UI_TESTING_SCENARIO"]
        let cacheURL = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).json")
        let repository = StubCharacterRepository(scenario: scenario)
        // Offline starts with a list saved by an earlier session.
        if scenario == "offline" {
            try? JSONEncoder().encode(repository.characters).write(to: cacheURL)
        }
        do {
            let database = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: FavoriteCharacter.self, configurations: database)
            return AppDependencies(
                repository: repository,
                listCache: FileCharacterListCache(fileURL: cacheURL),
                favorites: SwiftDataFavoritesRepository(container: container)
            )
        } catch {
            fatalError("Could not create the in-memory database: \(error)")
        }
    }
}

private actor StubCharacterRepository: CharacterRepository {
    private var failsFirstRequest: Bool
    private let isOffline: Bool
    nonisolated let characters: [RMCharacter]

    init(scenario: String?) {
        failsFirstRequest = scenario == "errorThenSuccess"
        isOffline = scenario == "offline"
        // A local picture, so that no row keeps a spinner running during the tests.
        let imageURL = URL.temporaryDirectory.appending(path: "ui-testing.png")
        let size = CGSize(width: 10, height: 10)
        try? UIGraphicsImageRenderer(size: size)
            .pngData { $0.fill(CGRect(origin: .zero, size: size)) }
            .write(to: imageURL)
        characters = [
            RMCharacter(
                id: 1, name: "Rick Sanchez", status: .alive, species: "Human", type: nil,
                gender: .male, originName: "Earth", locationName: "Citadel of Ricks",
                imageURL: imageURL, episodeCount: 51
            ),
            RMCharacter(
                id: 2, name: "Birdperson", status: .dead, species: "Alien", type: nil,
                gender: .male, originName: "Bird World", locationName: nil,
                imageURL: imageURL, episodeCount: 12
            ),
        ]
    }

    func characters(page: Int, name: String?, status: CharacterStatus?) async throws(CharacterError) -> CharacterPage {
        if isOffline { throw .offline }
        if failsFirstRequest {
            failsFirstRequest = false
            throw .server(statusCode: 500)
        }
        let matches = characters.filter { character in
            (name.map { $0.isEmpty || character.name.localizedStandardContains($0) } ?? true)
                && (status.map { character.status == $0 } ?? true)
        }
        return CharacterPage(characters: matches, nextPage: nil)
    }

    func character(id: Int) async throws(CharacterError) -> RMCharacter {
        guard let character = characters.first(where: { $0.id == id }) else { throw .notFound }
        return character
    }
}
#endif
