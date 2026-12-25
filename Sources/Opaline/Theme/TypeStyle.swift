import SwiftUI

/// The text styles of Opaline. All of them use Geologica, and their size follows Dynamic Type.
public enum TypeStyle: CaseIterable, Sendable {
  /// The first view of an app, on a wide screen. Use `TITLE` on a phone.
  case DISPLAY
  /// One for each screen.
  case TITLE
  /// The title of a pane or a sheet.
  case HEADING
  /// One large number with its unit.
  case FIGURE
  /// Paragraphs.
  case BODY
  /// Buttons, field labels, rows and menu items.
  case LABEL
  /// Help text, captions and badges. This is the smallest size.
  case NOTE

  var metrics: TypeMetrics {
    switch self {
    case .DISPLAY: TypeMetrics(size: 72, line: 72, weight: 600, tracking: -2.4, sharpness: 100, base: .largeTitle)
    case .TITLE: TypeMetrics(size: 44, line: 46, weight: 600, tracking: -1, sharpness: 100, base: .largeTitle)
    case .HEADING: TypeMetrics(size: 24, line: 30, weight: 600, tracking: -0.4, sharpness: 100, base: .title2)
    case .FIGURE: TypeMetrics(size: 34, line: 38, weight: 500, tracking: -0.8, sharpness: 100, base: .title)
    case .BODY: TypeMetrics(size: 16, line: 25, weight: 400, tracking: 0, sharpness: 0, base: .body)
    case .LABEL: TypeMetrics(size: 15, line: 20, weight: 500, tracking: 0, sharpness: 0, base: .callout)
    case .NOTE: TypeMetrics(size: 13, line: 18, weight: 400, tracking: 0, sharpness: 0, base: .footnote)
    }
  }
}

struct TypeMetrics: Sendable {
  let size: CGFloat
  let line: CGFloat          // Distance between two lines of text.
  let weight: CGFloat
  let tracking: CGFloat
  let sharpness: CGFloat     // Titles are in focus: 100 has sharp letters. 0 has soft letters.
  let base: Font.TextStyle   // The size follows this style of the system.
}

extension View {
  /// Sets the font, the line height and the letter spacing of the text in this view.
  public func type_style(_ style: TypeStyle) -> some View {
    modifier(TypeStyling(style.metrics))
  }

  /// Gives a view the text and the switches of Opaline. Put it at the root of the app.
  public func opaline_theme() -> some View {
    type_style(.BODY).toggleStyle(AccentSwitchStyle())
  }

  /// The title of a sheet, in the middle of its bar.
  public func sheet_title(_ title: LocalizedStringKey) -> some View {
    navigationTitle(title)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .principal) {
          Text(title).type_style(.LABEL).accessibilityAddTraits(.isHeader)
        }
      }
  }
}

private struct TypeStyling: ViewModifier {
  private let _metrics: TypeMetrics
  @ScaledMetric private var _scale: CGFloat
  @Environment(\.legibilityWeight) private var _legibility

  init(_ metrics: TypeMetrics) {
    _metrics = metrics
    __scale = ScaledMetric(wrappedValue: 1, relativeTo: metrics.base)
  }

  func body(content: Content) -> some View {
    let weight = _metrics.weight + (_legibility == .bold ? 200 : 0)
    content
      .font(Font(Typeface.make_font(size: _metrics.size * _scale, weight: weight, sharpness: _metrics.sharpness)))
      .lineHeight(.exact(points: _metrics.line * _scale))
      .tracking(_metrics.tracking * _scale)
  }
}
