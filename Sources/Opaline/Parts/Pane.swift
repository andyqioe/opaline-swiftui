import SwiftUI

/// The kind of glass in a pane.
public enum PaneGlass: Sendable {
  /// Glass with a tint. Text of all sizes is readable on it.
  case REGULAR
  /// Clear glass. Use it only below text of 24 points or more.
  case CLEAR

  fileprivate var material: Glass {
    switch self {
    case .REGULAR: .regular.tint(Palette.GLASS)
    case .CLEAR: .clear
    }
  }
}

extension View {
  /// Puts this view on a pane of Liquid Glass. Do not put a pane on a pane.
  public func pane(_ glass: PaneGlass = .REGULAR) -> some View {
    padding(Space.PANE).glassEffect(glass.material, in: .rect(cornerRadius: Radius.PANE))
  }
}
