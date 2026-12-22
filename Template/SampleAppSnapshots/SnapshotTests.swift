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

        app.buttons["trail.eagle-point"].tap()
        XCTAssertTrue(app.navigationBars["Eagle Point Summit"].waitForExistence(timeout: 5))
        snapshot("02-Detail")
    }
}
