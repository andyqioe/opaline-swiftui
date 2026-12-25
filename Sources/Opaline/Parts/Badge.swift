import SwiftUI

/// The state of a thing, in one or two words.
public struct Badge: View {
  /// Each mood has a color and an icon, so the color is not the only sign.
  public enum Mood: CaseIterable, Sendable {
    case GOOD, WARN, BAD

    fileprivate var color: Color {
      switch self {
      case .GOOD: Palette.GOOD
      case .WARN: Palette.WARN
      case .BAD: Palette.BAD
      }
    }

    fileprivate var icon: String {
      switch self {
      case .GOOD: "checkmark"
      case .WARN: "exclamationmark.triangle"
      case .BAD: "xmark.octagon"
      }
    }
  }

  private let _text: LocalizedStringKey
  private let _mood: Mood

  public init(_ text: LocalizedStringKey, mood: Mood) {
    _text = text
    _mood = mood
  }

  public var body: some View {
    Label(_text, systemImage: _mood.icon)
      .labelIconToTitleSpacing(Space.ICON)
      .type_style(.NOTE)
      .fontWeight(.medium)
      .foregroundStyle(_mood.color)
      .padding(.horizontal, Space.CONTROL)
      .padding(.vertical, Space.ICON)
      .background(_mood.color.opacity(0.14), in: .capsule)
  }
}
