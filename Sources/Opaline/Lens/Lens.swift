import SwiftUI

/// A piece of glass on the opal. Its frame sets its size.
///
/// Metal draws the glass together with the opal, so a lens is visible only in a view with `stone_background()`.
public struct Lens: View {
  private let _optics: LensOptics
  private let _corner_radius: CGFloat

  /// Without a corner radius, the lens is a circle or a capsule.
  public init(_ optics: LensOptics = LensOptics(), corner_radius: CGFloat = .greatestFiniteMagnitude) {
    _optics = optics
    _corner_radius = corner_radius
  }

  public var body: some View {
    Color.clear
      .contentShape(.rect(cornerRadius: _corner_radius))
      .anchorPreference(key: LensPlaces.self, value: .bounds) { bounds in
        [LensPlace(bounds: bounds, corner_radius: _corner_radius, optics: _optics)]
      }
  }
}

/// A lens in the layout of SwiftUI.
struct LensPlace {
  let bounds: Anchor<CGRect>
  let corner_radius: CGFloat
  let optics: LensOptics

  func find_shape(in area: GeometryProxy) -> LensShape {
    LensShape(frame: area[bounds], corner_radius: corner_radius, optics: optics)
  }
}

/// Each lens tells the stone its place.
struct LensPlaces: PreferenceKey {
  static var defaultValue: [LensPlace] { [] }

  static func reduce(value: inout [LensPlace], nextValue: () -> [LensPlace]) {
    value += nextValue()
  }
}
