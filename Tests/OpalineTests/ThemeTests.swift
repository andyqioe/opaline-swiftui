import CoreText
import SwiftUI
import Testing

@testable import Opaline

@MainActor
@Suite("Theme")
struct ThemeTests {
  @Test("The font has the weight and the sharpness of its style", arguments: TypeStyle.allCases)
  func makes_font(style: TypeStyle) throws {
    let metrics = style.metrics
    let font = Typeface.make_font(size: metrics.size, weight: metrics.weight, sharpness: metrics.sharpness)
    #expect((CTFontCopyFamilyName(font) as String).hasPrefix("Geologica"))
    #expect(CTFontGetSize(font) == metrics.size)
    let axes = try #require(CTFontCopyVariation(font) as? [UInt32: CGFloat])
    #expect(axes[Typeface.WEIGHT_AXIS] == metrics.weight)
    #expect(axes[Typeface.SHARPNESS_AXIS] ?? 0 == metrics.sharpness)
  }

  @Test("White text on the accent and on the remove color is readable", arguments: [Palette.ACCENT, Palette.REMOVE])
  func shows_white_text(ground: Color) {
    for theme in [ColorScheme.light, .dark] {
      #expect(_find_contrast(.white, ground, theme) >= 4.5)
    }
  }

  @Test(
    "Text on a pane is readable",
    arguments: [Color.primary, Palette.INK_SOFT, Palette.GOOD, Palette.WARN, Palette.BAD])
  func shows_text(text: Color) {
    for theme in [ColorScheme.light, .dark] {
      #expect(_find_contrast(text, _find_pane_color(theme), theme) >= 4.5)
    }
  }

  /// The tint of a pane on the color of the stone.
  private func _find_pane_color(_ theme: ColorScheme) -> Color {
    let stone = _resolve(Palette.STONE, theme)
    let glass = _resolve(Palette.GLASS, theme)
    let blend = { (below: Float, above: Float) in below + glass.opacity * (above - below) }
    return Color(
      Color.Resolved(
        red: blend(stone.red, glass.red), green: blend(stone.green, glass.green), blue: blend(stone.blue, glass.blue)))
  }

  /// The contrast ratio of WCAG 2.
  private func _find_contrast(_ text: Color, _ ground: Color, _ theme: ColorScheme) -> Float {
    let levels = [text, ground].map { color in _find_luminance(_resolve(color, theme)) + 0.05 }.sorted()
    return levels[1] / levels[0]
  }

  private func _find_luminance(_ color: Color.Resolved) -> Float {
    0.2126 * color.linearRed + 0.7152 * color.linearGreen + 0.0722 * color.linearBlue
  }

  private func _resolve(_ color: Color, _ theme: ColorScheme) -> Color.Resolved {
    var environment = EnvironmentValues()
    environment.colorScheme = theme
    return color.resolve(in: environment)
  }
}
