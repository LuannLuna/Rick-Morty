import XCTest

/// The rules are covered by the unit tests. These only check that the screens work together.
@MainActor
final class RickandMortyUITests: XCTestCase {
    private let app = XCUIApplication()
    private var list: ListScreen { ListScreen(app: app) }
    private var detail: DetailScreen { DetailScreen(app: app) }
    private var favorites: FavoritesScreen { FavoritesScreen(app: app) }

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTappingACharacterShowsItsDetail() {
        launch()

        open("Rick Sanchez")

        XCTAssertTrue(detail.row("Status", "Vivo").waitForExistence(timeout: 5))
        XCTAssertTrue(detail.row("Espécie", "Human").exists)
    }

    func testFavoritedCharacterAppearsInFavorites() {
        launch()
        favorite("Rick Sanchez")

        list.openFavorites()

        XCTAssertTrue(favorites.character("Rick Sanchez").waitForExistence(timeout: 5))
    }

    func testSwipingRemovesAFavorite() {
        launch()
        favorite("Rick Sanchez")
        list.openFavorites()
        XCTAssertTrue(favorites.character("Rick Sanchez").waitForExistence(timeout: 5))

        favorites.remove("Rick Sanchez")

        XCTAssertTrue(favorites.emptyState.waitForExistence(timeout: 5))
    }

    func testSearchWithoutMatchesShowsEmptyState() {
        launch()
        XCTAssertTrue(list.character("Rick Sanchez").waitForExistence(timeout: 5))

        list.search("zzz")

        XCTAssertTrue(list.noResults.waitForExistence(timeout: 5))
        XCTAssertFalse(list.character("Rick Sanchez").exists)
    }

    func testRetryAfterAnErrorLoadsTheList() {
        launch(scenario: "errorThenSuccess")
        XCTAssertTrue(list.retryButton.waitForExistence(timeout: 5))

        list.retryButton.tap()

        XCTAssertTrue(list.character("Rick Sanchez").waitForExistence(timeout: 5))
    }

    func testStatusFilterChangesTheList() {
        launch()
        XCTAssertTrue(list.character("Rick Sanchez").waitForExistence(timeout: 5))

        list.filter(by: "Morto")

        XCTAssertTrue(list.character("Rick Sanchez").waitForNonExistence(timeout: 5))
        XCTAssertTrue(list.character("Birdperson").waitForExistence(timeout: 5))
    }

    func testOfflineShowsTheSavedListWithANotice() {
        launch(scenario: "offline")

        XCTAssertTrue(list.offlineNotice.waitForExistence(timeout: 5))
        XCTAssertTrue(list.character("Rick Sanchez").exists)
    }

    private func launch(scenario: String = "success") {
        app.launchArguments = ["-ui-testing"]
        app.launchEnvironment = ["UI_TESTING_SCENARIO": scenario]
        app.launch()
    }

    private func open(_ name: String) {
        XCTAssertTrue(list.character(name).waitForExistence(timeout: 5))
        list.character(name).tap()
    }

    /// Favorites a character from its detail and goes back to the list.
    private func favorite(_ name: String) {
        open(name)
        XCTAssertTrue(detail.addToFavorites.waitForExistence(timeout: 5))
        detail.addToFavorites.tap()
        XCTAssertTrue(detail.removeFromFavorites.waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
    }
}
