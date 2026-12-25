// The Metal view of the stone. It draws an image only when a value changes. A screen at rest uses no GPU time.

import MetalKit
import SwiftUI

/// What the surface shows. All lengths are in points.
struct StoneScene: Equatable {
  var lighting: LightOptions
  var focus: Float
  var blur: Float
  var lenses: [LensShape]
}

struct StoneSurface: UIViewRepresentable {
  let scene: StoneScene

  func makeUIView(context: Context) -> StoneView { StoneView() }

  func updateUIView(_ view: StoneView, context: Context) { view.show_scene(scene) }
}

final class StoneView: MTKView {
  private var _scene: StoneScene?

  init() {
    super.init(frame: .zero, device: StoneRenderer.SHARED?.device)
    colorPixelFormat = .bgra8Unorm
    isPaused = true
    enableSetNeedsDisplay = true
    // The color below this view shows until the first image is ready.
    isOpaque = false
    backgroundColor = .clear
    (layer as? CAMetalLayer)?.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
  }

  @available(*, unavailable)
  required init(coder: NSCoder) { fatalError("Opaline does not use storyboards.") }

  func show_scene(_ scene: StoneScene) {
    guard scene != _scene else { return }
    _scene = scene
    setNeedsDisplay()
  }

  override func draw(_ area: CGRect) {
    guard let scene = _scene, let drawable = currentDrawable else { return }
    let scale = drawableSize.width / bounds.width
    let image = StoneImage(
      size: bounds.size,
      scale: Float(scale),
      lighting: scene.lighting,
      focus: scene.focus,
      blur: scene.blur,
      glasses: scene.lenses.map { lens in lens.make_glass(scale: scale) })
    guard let commands = StoneRenderer.SHARED?.draw_image(image, to: drawable.texture) else { return }
    commands.present(drawable)
    commands.commit()
  }
}
