import Foundation
import Testing
@testable import RickandMorty

struct FileCharacterListCacheTests {
    private let fileURL = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).json")

    @Test func savedListSurvivesANewInstance() async {
        let characters: [RMCharacter] = [.stub(id: 1), .stub(id: 2)]
        await FileCharacterListCache(fileURL: fileURL).save(characters)

        let loaded = await FileCharacterListCache(fileURL: fileURL).load()

        #expect(loaded == characters)
    }

    @Test func missingOrBrokenFileLoadsAsEmpty() async throws {
        let sut = FileCharacterListCache(fileURL: fileURL)
        #expect(await sut.load().isEmpty)

        try Data("not json".utf8).write(to: fileURL)
        #expect(await sut.load().isEmpty)
    }
}
