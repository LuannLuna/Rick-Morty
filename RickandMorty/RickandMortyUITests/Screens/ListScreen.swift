import XCTest

@MainActor
struct ListScreen {
    let app: XCUIApplication

    func character(_ name: String) -> XCUIElement {
        app.staticTexts[name].firstMatch
    }

    var retryButton: XCUIElement {
        app.buttons["Tentar novamente"]
    }

    /// The system's "no results" view.
    var noResults: XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", "resultado")).firstMatch
    }

    var offlineNotice: XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Sem conexão")).firstMatch
    }

    func filter(by status: String) {
        app.buttons["Filtrar por status"].tap()
        app.buttons[status].tap()
    }

    func search(_ text: String) {
        let field = app.searchFields.firstMatch
        field.tap()
        field.typeText(text)
    }

    func openFavorites() {
        app.tabBars.buttons["Favoritos"].tap()
    }
}
