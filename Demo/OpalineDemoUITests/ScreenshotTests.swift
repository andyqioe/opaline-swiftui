import XCTest

/// Takes the pictures of the README. It runs only when the variable SHOTS_DIR has a folder.
@MainActor
final class ScreenshotTests: XCTestCase {
  private let _app = XCUIApplication()

  override func setUp() async throws {
    continueAfterFailure = true
  }

  func test_light_opal() throws {
    XCUIDevice.shared.appearance = .light
    _app.launch()
    try _take_picture("lens_light")
    _app.buttons["Tune the lens"].tap()
    try _take_picture("tune_light")
    _app.buttons["Done"].tap()
    _app.tabBars.buttons["Cuts"].tap()
    try _take_picture("cuts_light")
    _app.buttons["Add a cut"].tap()
    try _take_picture("form_light")
    _app.buttons["Close"].firstMatch.tap()
    _app.tabBars.buttons["Light"].tap()
    try _take_picture("light_light")
    _app.tabBars.buttons["Parts"].tap()
    try _take_picture("parts_light")
  }

  func test_black_opal() throws {
    XCUIDevice.shared.appearance = .dark
    _app.launch()
    try _take_picture("lens_dark")
    _app.buttons["Tune the lens"].tap()
    try _take_picture("tune_dark")
    _app.buttons["Done"].tap()
    _app.tabBars.buttons["Cuts"].tap()
    try _take_picture("cuts_dark")
  }

  private func _take_picture(_ name: String) throws {
    let folder = try XCTUnwrap(ProcessInfo.processInfo.environment["SHOTS_DIR"], "Set SHOTS_DIR to a folder.")
    Thread.sleep(forTimeInterval: 1.5)  // The animations end.
    let file = URL(filePath: folder).appending(path: "\(name).png")
    try XCUIScreen.main.screenshot().pngRepresentation.write(to: file)
  }
}
