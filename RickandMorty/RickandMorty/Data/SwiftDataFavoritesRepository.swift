import Foundation
import SwiftData

struct SwiftDataFavoritesRepository: FavoritesRepository {
    /// The context does not keep the container alive, so the repository has to hold it.
    private let container: ModelContainer

    init(container: ModelContainer) {
        self.container = container
    }

    private var context: ModelContext {
        container.mainContext
    }

    func favorites() throws -> [RMCharacter] {
        let descriptor = FetchDescriptor<FavoriteCharacter>(sortBy: [SortDescriptor(\.addedAt)])
        return try context.fetch(descriptor).map { $0.toDomain() }
    }

    func add(_ character: RMCharacter) throws {
        // The unique id turns a repeated insert into an update.
        context.insert(FavoriteCharacter(character, addedAt: .now))
        try save()
    }

    func remove(id: Int) throws {
        try context.delete(model: FavoriteCharacter.self, where: #Predicate { $0.id == id })
        try save()
    }

    private func save() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
