import XCTest

/// Runs the accessibility audit of Xcode on each page, with the light opal and with the black opal.
@MainActor
final class AccessTests: XCTestCase {
  private static let _PAGES = ["Lens", "Cuts", "Light", "Parts"]

  private let _app = XCUIApplication()

  override func setUp() async throws {
    continueAfterFailure = true
    _app.launch()
  }

  func test_light_opal() throws {
    try _audit_pages("Light opal")
  }

  func test_black_opal() throws {
    try _audit_pages("Black opal")
  }

  private func _audit_pages(_ opal: String) throws {
    _app.select_opal(opal)
    for page in Self._PAGES {
      _app.open_page(page)
      try _app.performAccessibilityAudit { issue in
        let element = issue.element
        print("AUDIT \(opal) | \(page) | \(issue.compactDescription) | \(element?.elementType.rawValue ?? 0)",
          "| \(element?.label ?? "no element") | \(element?.frame ?? .zero) | \(issue.detailedDescription)")
        return false
      }
    }
  }
}
