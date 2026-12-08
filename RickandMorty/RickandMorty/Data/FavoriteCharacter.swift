import Foundation
import SwiftData

/// Copy of the character taken when it was favorited, so the list works offline.
@Model
final class FavoriteCharacter {
    @Attribute(.unique) var id: Int
    var name: String
    var status: String
    var species: String
    var type: String?
    var gender: String
    var originName: String?
    var locationName: String?
    var imageURL: URL?
    var episodeCount: Int
    var addedAt: Date

    init(_ character: RMCharacter, addedAt: Date) {
        id = character.id
        name = character.name
        status = character.status.rawValue
        species = character.species
        type = character.type
        gender = character.gender.rawValue
        originName = character.originName
        locationName = character.locationName
        imageURL = character.imageURL
        episodeCount = character.episodeCount
        self.addedAt = addedAt
    }

    func toDomain() -> RMCharacter {
        RMCharacter(
            id: id,
            name: name,
            status: CharacterStatus(rawValue: status) ?? .unknown,
            species: species,
            type: type,
            gender: CharacterGender(rawValue: gender) ?? .unknown,
            originName: originName,
            locationName: locationName,
            imageURL: imageURL,
            episodeCount: episodeCount
        )
    }
}
