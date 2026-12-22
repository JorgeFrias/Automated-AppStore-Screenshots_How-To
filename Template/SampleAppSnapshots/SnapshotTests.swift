import XCTest

/// Step 1 of the pipeline: the raw captures. `fastlane capture` runs this once per language in the Snapfile and
/// saves "<device>-<name>.png" under `fastlane/raw-screenshots/<language>/`. Frames picks them up by `<name>`.
///
/// Navigation never depends on the language: rows are found by accessibility identifier.
@MainActor
final class SnapshotTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testScreenshots() {
        let app = XCUIApplication()
        setupSnapshot(app)
        app.launch()

        snapshot("01-List")
        openTrail("eagle-point", named: "Eagle Point Summit", in: app)
        snapshot("02-Detail")
        goBack(in: app)
        openTrail("silverlake", named: "Silverlake Trail", in: app)
        snapshot("03-Lake")
        goBack(in: app)
        openTrail("lantern-peak", named: "Lantern Peak", in: app)
        snapshot("04-Peak")
    }

    /// Trail names aren't translated, so the navigation bar title is the same in every language.
    private func openTrail(_ id: String, named name: String, in app: XCUIApplication) {
        app.buttons["trail.\(id)"].tap()
        XCTAssertTrue(app.navigationBars[name].waitForExistence(timeout: 5))
    }

    /// The back button's label is translated, so tap it by position.
    private func goBack(in app: XCUIApplication) {
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["trail.cedar-ridge"].waitForExistence(timeout: 5))
    }
}
