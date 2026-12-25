import CoreGraphics

/// How the glass of a `Lens` bends the light of the opal.
public struct LensOptics: Equatable, Sendable {
  /// How much larger the opal is behind the middle of the glass.
  public var zoom: Double
  /// How far the rim bends the light. A value below 0 bends it in the other direction.
  public var bend: Double
  /// Width of the curved rim, from 0 to 1. At 1, the glass is a dome.
  public var depth: Double
  /// How much the rim separates the colors. 0 stops the effect.
  public var dispersion: Double
  /// Blur of the opal behind the glass, in points.
  public var frost: Double

  public init(
    zoom: Double = 1.25, bend: Double = 1.1, depth: Double = 0.6, dispersion: Double = 2.2, frost: Double = 0
  ) {
    self.zoom = zoom
    self.bend = bend
    self.depth = depth
    self.dispersion = dispersion
    self.frost = frost
  }
}

/// The place and the optics of one lens, in the points of the view that shows the stone.
struct LensShape: Equatable {
  var frame: CGRect
  var corner_radius: CGFloat
  var optics: LensOptics

  func make_glass(scale: Double) -> GlassShape {
    let extent = SIMD2<Double>(frame.width, frame.height) * scale / 2
    return GlassShape(
      center: SIMD2<Float>(SIMD2<Double>(frame.midX, frame.midY) * scale),
      extent: SIMD2<Float>(extent),
      radius: Float(min(corner_radius * scale, extent.min())),
      zoom: Float(optics.zoom),
      bend: Float(optics.bend),
      depth: Float(optics.depth),
      dispersion: Float(optics.dispersion),
      frost: Float(optics.frost * scale))
  }
}
