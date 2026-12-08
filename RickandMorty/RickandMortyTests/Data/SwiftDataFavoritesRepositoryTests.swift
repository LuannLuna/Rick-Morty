import Foundation
import SwiftData
import Testing
@testable import RickandMorty

struct SwiftDataFavoritesRepositoryTests {
    private func makeContainer(_ configuration: ModelConfiguration) throws -> ModelContainer {
        try ModelContainer(for: FavoriteCharacter.self, configurations: configuration)
    }

    private func inMemory() throws -> ModelContainer {
        try makeContainer(ModelConfiguration(isStoredInMemoryOnly: true))
    }

    @Test func keepsEveryFieldAndTheOrderOfAddition() throws {
        let container = try inMemory()
        let sut = SwiftDataFavoritesRepository(container: container)

        try sut.add(.stub(id: 2))
        try sut.add(.stub(id: 1))

        #expect(try sut.favorites() == [.stub(id: 2), .stub(id: 1)])
    }

    @Test func addingTwiceKeepsOneCopy() throws {
        let container = try inMemory()
        let sut = SwiftDataFavoritesRepository(container: container)

        try sut.add(.stub(id: 1))
        try sut.add(.stub(id: 1))

        #expect(try sut.favorites().count == 1)
    }

    @Test func removesOnlyTheGivenCharacter() throws {
        let container = try inMemory()
        let sut = SwiftDataFavoritesRepository(container: container)
        try sut.add(.stub(id: 1))
        try sut.add(.stub(id: 2))

        try sut.remove(id: 1)

        #expect(try sut.favorites() == [.stub(id: 2)])
    }

    @Test func favoritesSurviveReopeningTheDatabase() throws {
        let url = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: url) }
        do {
            let container = try makeContainer(ModelConfiguration(url: url))
            try SwiftDataFavoritesRepository(container: container).add(.stub(id: 7))
        }

        let reopened = try makeContainer(ModelConfiguration(url: url))

        #expect(try SwiftDataFavoritesRepository(container: reopened).favorites() == [.stub(id: 7)])
    }
}
