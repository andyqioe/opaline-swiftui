import XCTest

/// Takes the pictures of the README. It runs only when the variable SHOTS_DIR has a folder.
@MainActor
final class ScreenshotTests: XCTestCase {
  private static let _PARTS = [
    "Button", "Menu", "Alert", "Switch", "Checkbox", "Segments", "Radio group", "Slider", "Stepper", "Field",
    "Combobox", "Badge", "Progress", "Toast", "Pane", "Lens",
  ]

  private let _app = XCUIApplication()
  private var _folder = URL(filePath: "/")

  override func setUp() async throws {
    continueAfterFailure = false
    guard let folder = ProcessInfo.processInfo.environment["SHOTS_DIR"] else { throw XCTSkip("SHOTS_DIR is not set.") }
    _folder = URL(filePath: folder)
  }

  func test_light_opal() throws {
    _start_app(.light)
    try _take_picture("lens_light")
    _app.buttons["Tune the lens"].tap()
    try _take_picture("tune_light")
    _app.buttons["Done"].tap()
    _open_page("Cuts")
    try _take_picture("cuts_light")
    _app.buttons["Add a cut"].tap()
    _app.buttons["Add the cut"].tap()
    try _take_picture("form_light")
    _app.buttons["Cancel"].tap()
    _open_page("Parts")
    try _take_picture("parts_light")
    _app.searchFields.firstMatch.tap()
    _app.searchFields.firstMatch.typeText("slid")
    try _take_picture("search_light")
  }

  func test_black_opal() throws {
    _start_app(.dark)
    try _take_picture("lens_dark")
    _app.buttons["Tune the lens"].tap()
    try _take_picture("tune_dark")
    _app.buttons["Done"].tap()
    _open_page("Light")
    _app.swipeUp()
    try _take_picture("light_dark")
    _open_page("Cuts")
    try _take_picture("cuts_dark")
    _app.switches["Coral line 11 is set"].swipeLeft()
    _app.buttons["Remove the cut"].tap()
    try _take_picture("alert_dark")
    _app.alerts.buttons["Remove"].tap()
    try _take_picture("toast_dark")
  }

  func test_parts() throws {
    _start_app(.light)
    _open_page("Parts")
    for part in Self._PARTS {
      let row = _app.buttons[part].firstMatch
      if !row.isHittable { _app.swipeUp() }
      row.tap()
      try _take_picture("part_\(part.lowercased().replacing(" ", with: "_"))")
      _app.navigationBars.buttons.firstMatch.tap()
    }
  }

  /// Run this test on an iPad.
  func test_wide() throws {
    XCUIDevice.shared.orientation = .landscapeLeft
    _start_app(.light)
    try _take_picture("wide_lens")
    _app.buttons["Cuts"].firstMatch.tap()
    try _take_picture("wide_cuts")
  }

  private func _start_app(_ appearance: XCUIDevice.Appearance) {
    XCUIDevice.shared.appearance = appearance
    _app.launch()
  }

  private func _open_page(_ name: String) {
    _app.tabBars.buttons[name].tap()
  }

  private func _take_picture(_ name: String) throws {
    Thread.sleep(forTimeInterval: 1.5)  // The animations end.
    try XCUIScreen.main.screenshot().pngRepresentation.write(to: _folder.appending(path: "\(name).png"))
  }
}
