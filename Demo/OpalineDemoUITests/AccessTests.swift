import XCTest

/// Runs the accessibility audit of Xcode on each page, with the light opal and with the black opal.
@MainActor
final class AccessTests: XCTestCase {
  private static let _PAGES = ["Lens", "Cuts", "Light", "Parts"]
  private static let _TITLES = ["Hold it to the light", "Cutting list", "How the light goes through"]
  // The audit reads the wrong colors on Liquid Glass. ThemeTests has the contrast.
  // One audit of all types is too slow for a small computer, so each type has its own audit.
  private static let _TYPES: [XCUIAccessibilityAuditType] = [
    .dynamicType, .elementDetection, .hitRegion, .sufficientElementDescription, .textClipped, .trait,
  ]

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
      try _audit_page()
    }
  }

  private func _audit_page() throws {
    for type in Self._TYPES {
      try _app.performAccessibilityAudit(for: type) { issue in self._is_known(issue) }
    }
  }

  /// Finds the reports that are not problems of the app.
  private func _is_known(_ issue: XCUIAccessibilityAuditIssue) -> Bool {
    let label = issue.element?.label ?? ""
    // The search field is a control of iOS. The app cannot change its font.
    let is_search_field = issue.detailedDescription.contains("UISearchBar")
    // The lines of a title are nearer than the font asks, but all letters show.
    let is_title = issue.auditType == .textClipped && Self._TITLES.contains(label)
    // The name of the part is “Button”.
    let is_part_name = issue.auditType == .trait && label == "Button"
    let is_known = [is_search_field, is_title, is_part_name].contains(true)
    if !is_known { print("AUDIT", issue.compactDescription, "|", label, "|", issue.detailedDescription) }
    return is_known
  }
}
