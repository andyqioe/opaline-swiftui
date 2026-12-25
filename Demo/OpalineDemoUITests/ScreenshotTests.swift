import XCTest

/// Takes the pictures of the README. It runs only when the variable SHOTS_DIR has a folder.
@MainActor
final class ScreenshotTests: XCTestCase {
  private static let _PARTS = [
    "Button", "Menu", "Alert", "Switch", "Checkbox", "Segments", "Radio group", "Slider", "Stepper", "Field",
    "Combobox", "Badge", "Progress", "Toast", "Pane", "Lens",
  ]
  /// The buttons that open these parts.
  private static let _OPENERS = ["Menu": "Actions", "Alert": "Remove this cut", "Toast": "Remove a cut"]

  private let _app = XCUIApplication()
  private var _folder = URL(filePath: "/")

  override func setUp() async throws {
    continueAfterFailure = false
    guard let folder = ProcessInfo.processInfo.environment["SHOTS_DIR"] else { throw XCTSkip("SHOTS_DIR is not set.") }
    _folder = URL(filePath: folder)
    _app.launch()
  }

  func test_light_opal() throws {
    _app.select_opal("Light opal")
    try _take_picture("lens_light")
    _app.buttons["Tune the lens"].tap()
    try _take_picture("tune_light")
    _app.buttons["Done"].tap()
    _app.open_page("Cuts")
    try _take_picture("cuts_light")
    _app.buttons["Actions for Night vein 2"].tap()
    try _take_picture("menu_light")
    _app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7)).tap()  // Closes the menu.
    _app.buttons["Add a cut"].tap()
    try _take_picture("form_light")
    _app.buttons["Add the cut"].tap()
    try _take_picture("error_light")
    _app.buttons["Cancel"].tap()
    _app.open_page("Light")
    try _take_picture("light_light")
    _app.open_page("Parts")
    try _take_picture("parts_light")
    _app.searchFields.firstMatch.tap()
    _app.searchFields.firstMatch.typeText("slid")
    try _take_picture("search_light")
  }

  func test_black_opal() throws {
    _app.select_opal("Black opal")
    try _take_picture("lens_black")
    _app.buttons["Tune the lens"].tap()
    try _take_picture("tune_black")
    _app.buttons["Done"].tap()
    _app.open_page("Light")
    _app.swipeUp()
    try _take_picture("light_black")
    _app.open_page("Cuts")
    try _take_picture("cuts_black")
    _app.ask_remove("Coral line 11")
    try _take_picture("alert_black")
    _app.alerts.buttons["Remove"].tap()
    try _take_picture("toast_black")
  }

  func test_parts() throws {
    for part in Self._PARTS { try _show_part(part) }
  }

  func test_large_text() throws {
    _app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
    _app.launch()
    try _take_picture("large_lens")
    _app.swipeUp()
    try _take_picture("large_lens_end")
    _app.open_page("Cuts")
    try _take_picture("large_cuts")
    _app.buttons["Add a cut"].tap()
    try _take_picture("large_form")
  }

  /// Run this test on an iPad.
  func test_wide() throws {
    XCUIDevice.shared.orientation = .landscapeLeft
    try _take_picture("wide_lens")
    _app.find_label("Cuts").tap()  // In a sidebar, a tab is not a button.
    try _take_picture("wide_cuts")
  }

  private func _show_part(_ part: String) throws {
    _app.launch()  // This closes the menu or the alert of the last part.
    _app.open_page("Parts")
    let link = _app.scrollViews.buttons[part].firstMatch  // A tab has the same name as one part.
    if !link.isHittable { _app.swipeUp() }
    link.tap()
    if let opener = Self._OPENERS[part] { _app.buttons[opener].tap() }
    try _take_picture("part_\(part.lowercased().replacing(" ", with: "_"))")
  }

  private func _take_picture(_ name: String) throws {
    Thread.sleep(forTimeInterval: 1.5)  // The animations end.
    try XCUIScreen.main.screenshot().pngRepresentation.write(to: _folder.appending(path: "\(name).png"))
  }
}
