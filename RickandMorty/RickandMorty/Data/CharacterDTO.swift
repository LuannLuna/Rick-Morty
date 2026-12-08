import Foundation

nonisolated struct CharacterPageDTO: Decodable, Sendable {
    struct Info: Decodable, Sendable {
        let next: String?
    }

    let info: Info
    let results: [CharacterDTO]

    func toDomain() -> CharacterPage {
        CharacterPage(characters: results.map { $0.toDomain() }, nextPage: nextPage)
    }

    private var nextPage: Int? {
        guard let next = info.next, let components = URLComponents(string: next) else { return nil }
        return components.queryItems?.first { $0.name == "page" }?.value.flatMap(Int.init)
    }
}

nonisolated struct CharacterDTO: Decodable, Sendable {
    struct Place: Decodable, Sendable {
        let name: String

        /// The API sends the text "unknown" for places it does not know.
        var knownName: String? {
            name == "unknown" ? nil : name
        }
    }

    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: Place
    let location: Place
    let image: String
    let episode: [String]

    func toDomain() -> RMCharacter {
        RMCharacter(
            id: id,
            name: name,
            status: domainStatus,
            species: species,
            type: type.isEmpty ? nil : type,
            gender: domainGender,
            originName: origin.knownName,
            locationName: location.knownName,
            imageURL: URL(string: image),
            episodeCount: episode.count
        )
    }

    private var domainStatus: CharacterStatus {
        switch status.lowercased() {
        case "alive": .alive
        case "dead": .dead
        default: .unknown
        }
    }

    private var domainGender: CharacterGender {
        switch gender.lowercased() {
        case "female": .female
        case "male": .male
        case "genderless": .genderless
        default: .unknown
        }
    }
}
