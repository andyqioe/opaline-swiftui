import XCTest

/// Uses the demo app as a person does.
@MainActor
final class BenchTests: XCTestCase {
  private let _app = XCUIApplication()

  override func setUp() async throws {
    continueAfterFailure = false
    _app.launch()
  }

  func test_move_lens() {
    let lens = _app.find_label("Round lens")
    let start = lens.frame
    let finger = lens.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
    finger.press(forDuration: 0.1, thenDragTo: finger.withOffset(CGVector(dx: -120, dy: 40)))
    XCTAssertEqual(lens.frame.midX, start.midX - 120, accuracy: 12)
    XCTAssertEqual(lens.frame.midY, start.midY + 40, accuracy: 12)
  }

  func test_tune_lens() {
    let lens = _app.find_label("Round lens")
    let start = lens.frame
    _app.buttons["Tune the lens"].tap()
    _app.sliders["Size"].adjust(toNormalizedSliderPosition: 0)
    XCTAssertLessThan(lens.frame.width, 0.6 * start.width)
    _app.buttons["Reset"].tap()
    XCTAssertEqual(lens.frame.width, start.width, accuracy: 1)
    _app.buttons["Done"].tap()
    XCTAssertTrue(_app.sliders["Size"].waitForNonExistence(timeout: 5))
  }

  func test_set_cut() {
    _app.open_page("Cuts")
    XCTAssertTrue(_app.find_label("1 of 3 set").exists)
    _app.switches["Night vein 2 is set"].tap()
    XCTAssertTrue(_app.find_label("2 of 3 set").waitForExistence(timeout: 5))
  }

  func test_add_cut() {
    _app.open_page("Cuts")
    _app.buttons["Add a cut"].tap()
    _app.buttons["Add the cut"].tap()
    XCTAssertTrue(_app.find_label("Enter a name, for example Blue ridge 8.").waitForExistence(timeout: 5))
    _app.textFields["Name"].typeText("Blue ridge 8")
    _app.buttons["Add the cut"].tap()
    XCTAssertTrue(_app.find_label("Enter a number above 0, for example 4.20.").waitForExistence(timeout: 5))
    _app.textFields["Weight"].typeText("3.5")
    _app.buttons["Add the cut"].tap()
    XCTAssertTrue(_app.find_label("The cut is saved.").waitForExistence(timeout: 5))
    XCTAssertTrue(_app.find_label("1 of 4 set").exists)
  }

  func test_undo_remove() {
    _app.open_page("Cuts")
    _app.ask_remove("Coral line 11")
    _app.alerts.buttons["Remove"].tap()
    let row = _app.switches["Coral line 11 is set"]
    XCTAssertTrue(row.waitForNonExistence(timeout: 5))
    _app.buttons["Undo"].tap()
    XCTAssertTrue(row.waitForExistence(timeout: 5))
  }

  func test_select_origin() {
    _app.open_page("Parts")
    _app.buttons["Radio group"].tap()
    XCTAssertTrue(_app.buttons["Queensland"].isSelected)
    _app.buttons["Wollo"].tap()
    XCTAssertTrue(_app.buttons["Wollo"].isSelected)
    XCTAssertFalse(_app.buttons["Queensland"].isSelected)
  }

  func test_find_part() {
    _app.open_page("Parts")
    _app.searchFields.firstMatch.tap()
    _app.searchFields.firstMatch.typeText("slid")
    XCTAssertTrue(_app.buttons["Slider"].waitForExistence(timeout: 5))
    XCTAssertFalse(_app.buttons["Badge"].exists)
    _app.buttons["Slider"].tap()
    XCTAssertTrue(_app.sliders["Weight"].waitForExistence(timeout: 5))
  }
}
