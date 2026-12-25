import SwiftUI

extension EnvironmentValues {
  /// Opening of the macro lens that looks at the opal, as an f-number. At f/16, all of the opal is sharp.
  @Entry public var stone_aperture: Double = 2.8

  /// Tilt of the light on the opal, from -1 to 1 on each axis. The tilt of the device adds to it.
  @Entry public var stone_light: SIMD2<Double> = .zero
}

extension View {
  /// Puts the opal behind this view, and draws the glass of each `Lens` in this view.
  ///
  /// - Parameter is_focused: Set it to `false` while a dialog is open. The opal then goes out of focus.
  public func stone_background(is_focused: Bool = true) -> some View {
    modifier(StoneBackground(is_focused: is_focused))
  }
}

private struct StoneBackground: ViewModifier {
  let is_focused: Bool
  @Environment(\.colorScheme) private var _theme
  @Environment(\.accessibilityReduceMotion) private var _is_still
  @Environment(\.stone_aperture) private var _aperture
  @Environment(\.stone_light) private var _light

  func body(content: Content) -> some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .backgroundPreferenceValue(LensPlaces.self) { places in
        GeometryReader { area in
          _show_stone(lenses: places.map { place in place.find_shape(in: area) })
        }
        .background(Palette.STONE)
        .ignoresSafeArea()
        .accessibilityHidden(true)
      }
  }

  private func _show_stone(lenses: [LensShape]) -> some View {
    let tone: Double = _theme == .dark ? 0 : 1
    let focus: Double = is_focused ? 1 : 0
    let canvas = StoneCanvas(
      tone: tone, focus: focus, aperture: _aperture, light: _light, is_still: _is_still, lenses: lenses)
    return canvas
      .animation(_is_still ? nil : .linear(duration: 0.9), value: tone)
      .animation(_is_still ? nil : .easeOut(duration: 0.42), value: focus)
      .onAppear { Tilt.SHARED.add_watcher() }
      .onDisappear { Tilt.SHARED.remove_watcher() }
  }
}

/// During an animation, SwiftUI gives this view a new tone and a new focus for each frame.
@Animatable
private struct StoneCanvas: View {
  var tone: Double
  var focus: Double
  @AnimatableIgnored var aperture: Double
  @AnimatableIgnored var light: SIMD2<Double>
  @AnimatableIgnored var is_still: Bool
  @AnimatableIgnored var lenses: [LensShape]

  var body: some View {
    let tilt = is_still ? .zero : Tilt.SHARED.angle
    StoneSurface(
      scene: StoneScene(
        lighting: LightOptions(light: SIMD2<Float>(light * Tilt.RANGE + tilt), tone: Float(tone)),
        focus: Float(focus),
        blur: Float(2.8 / aperture),
        lenses: lenses))
  }
}
