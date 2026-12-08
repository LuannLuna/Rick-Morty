import XCTest

/// Runs the system's accessibility audit on the main screens.
@MainActor
final class AccessibilityAuditTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        app.launchArguments = ["-ui-testing"]
        app.launch()
        XCTAssertTrue(ListScreen(app: app).character("Rick Sanchez").waitForExistence(timeout: 5))
    }

    func testList() throws {
        // The search field is drawn by `.searchable`.
        try app.performAccessibilityAudit { issue in
            issue.auditType == .textClipped && issue.element?.elementType == .searchField
        }
    }

    func testDetail() throws {
        ListScreen(app: app).character("Rick Sanchez").tap()
        XCTAssertTrue(DetailScreen(app: app).addToFavorites.waitForExistence(timeout: 5))

        try app.performAccessibilityAudit()
    }

    func testEmptyFavorites() throws {
        ListScreen(app: app).openFavorites()
        XCTAssertTrue(FavoritesScreen(app: app).emptyState.waitForExistence(timeout: 5))

        // The texts are styled by `ContentUnavailableView`.
        let systemTexts = ["Nenhum favorito ainda", "Toque no coração"]
        try app.performAccessibilityAudit { issue in
            guard issue.auditType == .dynamicType, let label = issue.element?.label else { return false }
            return systemTexts.contains { label.hasPrefix($0) }
        }
    }
}
