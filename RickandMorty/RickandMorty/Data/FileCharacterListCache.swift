import Foundation
import os

/// Stores the list as JSON in Caches. The system may delete it, which is fine for a cache.
actor FileCharacterListCache: CharacterListCache {
    private let fileURL: URL
    private let logger = Logger(subsystem: "com.luannluna.RickandMorty", category: "listCache")

    init(fileURL: URL = .cachesDirectory.appending(path: "character-list.json")) {
        self.fileURL = fileURL
    }

    func save(_ characters: [RMCharacter]) {
        do {
            try JSONEncoder().encode(characters).write(to: fileURL, options: .atomic)
        } catch {
            logger.error("Could not save the list: \(error)")
        }
    }

    func load() -> [RMCharacter] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([RMCharacter].self, from: data)) ?? []
    }
}
