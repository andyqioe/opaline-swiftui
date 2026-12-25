import XCTest

@MainActor
final class ProbeTests: XCTestCase {
  func test_checkbox() { _remove(in: "Checkbox") }
  func test_switch() { _remove(in: "Switch") }
  func test_row() { _remove(in: "Stepper") }
  func test_menu() { _remove(in: "Slider") }

  private func _remove(in part: String) {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    app.open_page("Parts")
    app.scrollViews.buttons[part].firstMatch.tap()
    let button = app.buttons["Remove the last"]
    XCTAssertTrue(button.waitForExistence(timeout: 5))
    button.tap()
    Thread.sleep(forTimeInterval: 2)
    XCTAssertEqual(app.state, .runningForeground, part)
    button.tap()
    Thread.sleep(forTimeInterval: 2)
    XCTAssertEqual(app.state, .runningForeground, part)
  }
}
