import XCTest

/// The moves that all tests of the demo app share.
extension XCUIApplication {
  func open_page(_ name: String) {
    tabBars.buttons[name].tap()
  }

  /// Selects the opal in the menu of the app. With xcodebuild, `XCUIDevice.appearance` has no effect:
  /// https://developer.apple.com/forums/thread/812656
  func select_opal(_ name: String) {
    buttons["Opal"].tap()
    buttons[name].tap()
  }

  /// Opens the menu of a cut, and starts the alert that asks before it removes the cut.
  func ask_remove(_ name: String) {
    buttons["Actions for \(name)"].tap()
    buttons["Remove the cut"].tap()
  }

  /// An element with this label. SwiftUI selects the type of the element.
  func find_label(_ label: String) -> XCUIElement {
    descendants(matching: .any)[label].firstMatch
  }
}
