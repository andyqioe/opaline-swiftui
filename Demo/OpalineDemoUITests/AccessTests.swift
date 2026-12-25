import XCTest

/// Runs the accessibility audit of Xcode on each page, with the light opal and with the black opal.
@MainActor
final class AccessTests: XCTestCase {
  private static let _PAGES = ["Lens", "Cuts", "Light", "Parts"]

  private let _app = XCUIApplication()

  override func setUp() async throws {
    continueAfterFailure = true
  }

  func test_light_opal() throws {
    try _audit_pages(.light)
  }

  func test_black_opal() throws {
    try _audit_pages(.dark)
  }

  private func _audit_pages(_ appearance: XCUIDevice.Appearance) throws {
    XCUIDevice.shared.appearance = appearance
    _app.launch()
    for page in Self._PAGES {
      _app.tabBars.buttons[page].tap()
      try XCTContext.runActivity(named: page) { _ in try _app.performAccessibilityAudit() }
    }
  }
}
