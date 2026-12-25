import SwiftUI

/// The colors of Opaline. Each color has a value for the light opal and a value for the black opal.
public enum Palette {
  // MARK: Ground and text

  /// The color below the opal. It shows before the GPU draws the first image. Do not put text on it.
  public static let STONE = _make_color(light: 0x5B86_E8FF, dark: 0x0D12_45FF)
  /// Titles, body text, labels and icons on glass.
  public static let INK = _make_color(light: 0x1710_3AFF, dark: 0xF4F2_FFFF)
  /// Help text, captions and placeholders on glass.
  public static let INK_SOFT = _make_color(light: 0x352B_60FF, dark: 0xD9D4_F7FF)
  /// The line between two rows on a pane. It is decoration and carries no meaning.
  public static let LINE = _make_color(light: 0x1710_3A29, dark: 0xF4F2_FF2E)

  // MARK: Controls

  /// The primary action, the selected mark, and the part of a track that is full. White text on it is readable.
  public static let ACCENT = _make_color(light: 0x4A35_D9FF, dark: 0x5A46_EEFF)
  /// An action that removes something. White text on it is readable.
  public static let REMOVE = _make_color(light: 0xCF25_50FF, dark: 0xC62A_52FF)

  // MARK: Status

  /// Text and icon for a good result. Add a word or an icon.
  public static let GOOD = _make_color(light: 0x064A_3BFF, dark: 0x7DF2_C8FF)
  /// Text and icon for a caution. Add a word or an icon.
  public static let WARN = _make_color(light: 0x5E33_00FF, dark: 0xFFD2_7AFF)
  /// Text and icon for an error. Add a word or an icon.
  public static let BAD = _make_color(light: 0x840C_2DFF, dark: 0xFFB0_B9FF)

  // MARK: Glass

  /// The tint of a pane.
  public static let GLASS = _make_color(light: 0xEEF2_FF99, dark: 0x120E_36A3)
  /// The tint of a field, a badge or a track on a pane.
  public static let FIELD = _make_color(light: 0xF6F8_FF8F, dark: 0x2923_6BB3)

  // MARK: Fire. Each color comes from one sphere diameter in the opal. Use them for charts and marks, never for text.

  /// The fire of a sphere of 195 nm.
  public static let FIRE_VIOLET = _make_color(0x6962_F8FF)
  /// The fire of a sphere of 210 nm. This is the primary fire color.
  public static let FIRE_CYAN = _make_color(0x18DC_F1FF)
  /// The fire of a sphere of 224 nm.
  public static let FIRE_GREEN = _make_color(0x58E3_A5FF)
  /// The fire of a sphere of 241 nm.
  public static let FIRE_YELLOW = _make_color(0xE9E0_5EFF)
  /// The fire of a sphere of 247 nm.
  public static let FIRE_ORANGE = _make_color(0xE7A9_63FF)
  /// The fire of a sphere of 262 nm.
  public static let FIRE_CORAL = _make_color(0xF179_76FF)

  private static func _make_color(_ rgba: UInt32) -> Color {
    _make_color(light: rgba, dark: rgba)
  }

  private static func _make_color(light: UInt32, dark: UInt32) -> Color {
    Color(uiColor: UIColor { traits in _read_rgba(traits.userInterfaceStyle == .dark ? dark : light) })
  }

  private static func _read_rgba(_ rgba: UInt32) -> UIColor {
    let channels = [24, 16, 8, 0].map { shift in CGFloat((rgba >> shift) & 0xFF) / 255 }
    return UIColor(red: channels[0], green: channels[1], blue: channels[2], alpha: channels[3])
  }
}
