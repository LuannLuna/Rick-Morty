import SwiftUI

@main
struct RickAndMortyApp: App {
    private let repository: any CharacterRepository = RemoteCharacterRepository()

    var body: some Scene {
        WindowGroup {
            RootView(repository: repository)
                .asyncImageURLSession(.images)
        }
    }
}
