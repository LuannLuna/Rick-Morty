import XCTest

@MainActor
struct DetailScreen {
    let app: XCUIApplication

    /// A row is one element holding the label and the value.
    func row(_ label: String, _ value: String) -> XCUIElement {
        let predicate = NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@", label, value)
        return app.descendants(matching: .any).matching(predicate).firstMatch
    }

    var addToFavorites: XCUIElement {
        app.buttons["Adicionar aos favoritos"]
    }

    var removeFromFavorites: XCUIElement {
        app.buttons["Remover dos favoritos"]
    }
}
