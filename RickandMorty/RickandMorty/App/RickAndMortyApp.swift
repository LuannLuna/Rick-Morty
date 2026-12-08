import SwiftUI

@main
struct RickAndMortyApp: App {
    @State private var coordinator = AppCoordinator(dependencies: AppDependencies.make())

    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
                .asyncImageURLSession(.images)
        }
    }
}
