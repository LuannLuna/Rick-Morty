import XCTest

@MainActor
struct FavoritesScreen {
    let app: XCUIApplication

    func character(_ name: String) -> XCUIElement {
        app.staticTexts[name].firstMatch
    }

    var emptyState: XCUIElement {
        let predicate = NSPredicate(format: "label CONTAINS %@", "Nenhum favorito ainda")
        return app.descendants(matching: .any).matching(predicate).firstMatch
    }

    func remove(_ name: String) {
        character(name).swipeLeft()
        app.buttons["Remover dos favoritos"].tap()
    }
}
