import Foundation

nonisolated struct RemoteCharacterRepository: CharacterRepository {
    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.client = client
    }

    func characters(page: Int, name: String?, status: CharacterStatus?) async throws(CharacterError) -> CharacterPage {
        var query = [URLQueryItem(name: "page", value: String(page))]
        if let name, !name.isEmpty {
            query.append(URLQueryItem(name: "name", value: name))
        }
        if let status {
            // The raw values match the ones the API accepts.
            query.append(URLQueryItem(name: "status", value: status.rawValue))
        }
        do {
            let dto: CharacterPageDTO = try await client.get("character", query: query)
            return dto.toDomain()
        } catch .notFound {
            // The API answers 404 when a search has no matches.
            return CharacterPage(characters: [], nextPage: nil)
        }
    }

    func character(id: Int) async throws(CharacterError) -> RMCharacter {
        let dto: CharacterDTO = try await client.get("character/\(id)")
        return dto.toDomain()
    }
}
