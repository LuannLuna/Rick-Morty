import Testing
@testable import RickandMorty

struct AppTabTests {
    @Test func tabsKeepExpectedOrder() {
        #expect(AppTab.allCases == [.characters, .favorites])
    }
}
