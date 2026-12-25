// Draws the opal and the glass of each lens. This file knows Metal, and it does not know SwiftUI.

import Metal
import OSLog
import UIKit

/// The light that falls on the stone. light.metal has the same structure, in the same order.
struct LightOptions: Equatable {
  var light: SIMD2<Float>  // Tilt of the light.
  var tone: Float          // Body tone. 1 is light opal. 0 is black opal.
}

/// How the macro lens sees the stone. lens.metal has the same structure, in the same order.
struct ViewOptions {
  var size: SIMD2<Float>
  var light: SIMD2<Float>
  var veil: SIMD3<Float>
  var blur: Float
  var focus: Float
  var scale: Float
  var glass_count: UInt32
}

/// One piece of glass, in px. lens.metal has the same structure, in the same order.
struct GlassShape: Equatable {
  var center: SIMD2<Float>
  var extent: SIMD2<Float>  // Half of the size.
  var radius: Float
  var zoom: Float
  var bend: Float
  var depth: Float
  var dispersion: Float
  var frost: Float
}

/// All that one image shows.
struct StoneImage {
  var size: CGSize      // Size of the view, in points.
  var scale: Float      // px for each point.
  var lighting: LightOptions
  var focus: Float      // 1 has the vein in focus. 0 has all of the stone out of focus.
  var blur: Float       // Blur out of focus. 1 is the blur at f/2.8.
  var glasses: [GlassShape]
}

/// The textures of one stone. The lattice and the body do not change after the carve pass.
private final class CarvedStone {
  let lattice: any MTLTexture
  let body: any MTLTexture
  let scene: any MTLTexture
  var lighting: LightOptions?  // The light in the scene. It is nil before the first light pass.

  init(lattice: any MTLTexture, body: any MTLTexture, scene: any MTLTexture) {
    self.lattice = lattice
    self.body = body
    self.scene = scene
  }
}

@MainActor
final class StoneRenderer {
  /// All stones use one renderer. It is nil when the device cannot draw the stone.
  static let SHARED: StoneRenderer? = {
    do {
      return try StoneRenderer()
    } catch {
      Logger(subsystem: "Opaline", category: "Stone").error("Metal cannot draw the stone: \(error)")
      return nil
    }
  }()

  let device: any MTLDevice
  private(set) var image_count = 0

  private static let _DENSITY = 2.0             // Stone texels for each point.
  private static let _MAX_TEXELS = 2_600_000.0  // A larger stone uses more memory and shows no more detail.
  private static let _BLUR_SHARE: Float = 0.06  // Blur at f/2.8, as a part of the longer side.
  private static let _MAX_STONES = 2            // One for each direction of the device.
  private static let _MAX_GLASSES = 64          // Metal copies a maximum of 4 KB of options for a pass.
  private static let _VEIL_LIGHT = SIMD3<Float>(0.1022, 0.1329, 0.4793)  // #5a66b8, linear.
  private static let _VEIL_BLACK = SIMD3<Float>(0.0116, 0.0144, 0.1301)  // #1c2065, linear.
  private static let _NO_GLASS = GlassShape(
    center: .zero, extent: .zero, radius: 0, zoom: 1, bend: 0, depth: 0, dispersion: 0, frost: 0)

  private let _queue: any MTLCommandQueue
  private let _carve_pass: any MTLRenderPipelineState
  private let _light_pass: any MTLRenderPipelineState
  private let _lens_pass: any MTLRenderPipelineState
  private let _spectrum: any MTLTexture
  private let _stones = NSCache<NSValue, CarvedStone>()

  private init() throws {
    guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
      throw StoneError.NO_DEVICE
    }
    guard let spectrum = device.make_spectrum() else { throw StoneError.NO_MEMORY }
    let library = try device.makeDefaultLibrary(bundle: .module)
    self.device = device
    _queue = queue
    _spectrum = spectrum
    _carve_pass = try device.make_pass("carve_stone", in: library, formats: [.rgba16Float, .rgba16Float])
    _light_pass = try device.make_pass("light_stone", in: library, formats: [.rgba16Float])
    _lens_pass = try device.make_pass("show_stone", in: library, formats: [.bgra8Unorm])
    _stones.countLimit = Self._MAX_STONES
  }

  /// Draws one image into the target. The caller presents the target and commits the commands.
  func draw_image(_ image: StoneImage, to target: any MTLTexture) -> (any MTLCommandBuffer)? {
    guard let commands = _queue.makeCommandBuffer(), let stone = _find_stone(image.size, commands) else { return nil }
    _light_stone(stone, image.lighting, commands)
    let texels = Float(max(stone.scene.width, stone.scene.height))
    let glasses = Array(image.glasses.prefix(Self._MAX_GLASSES))
    let view = ViewOptions(
      size: SIMD2(Float(target.width), Float(target.height)),
      light: image.lighting.light,
      veil: Self._VEIL_BLACK + image.lighting.tone * (Self._VEIL_LIGHT - Self._VEIL_BLACK),
      blur: image.blur * Self._BLUR_SHARE * texels,
      focus: image.focus,
      scale: image.scale,
      glass_count: UInt32(glasses.count))
    commands.run_pass(_lens_pass, to: [target], reads: [stone.scene]) { encoder in
      encoder.set_options([view], at: 0)
      encoder.set_options(glasses.isEmpty ? [Self._NO_GLASS] : glasses, at: 1)
    }
    image_count += 1
    return commands
  }

  /// Carves the stone when no stone has this size.
  private func _find_stone(_ size: CGSize, _ commands: any MTLCommandBuffer) -> CarvedStone? {
    let key = NSValue(cgSize: size)
    if let stone = _stones.object(forKey: key) { return stone }
    let density = min(Self._DENSITY, (Self._MAX_TEXELS / (size.width * size.height)).squareRoot())
    let width = max(1, Int((size.width * density).rounded()))
    let height = max(1, Int((size.height * density).rounded()))
    guard
      let lattice = device.make_target(width, height, has_mips: false),
      let body = device.make_target(width, height, has_mips: false),
      let scene = device.make_target(width, height, has_mips: true)
    else { return nil }
    commands.run_pass(_carve_pass, to: [lattice, body], reads: []) { encoder in
      encoder.set_options([SIMD2(Float(width), Float(height))], at: 0)
    }
    let stone = CarvedStone(lattice: lattice, body: body, scene: scene)
    _stones.setObject(stone, forKey: key)
    return stone
  }

  private func _light_stone(_ stone: CarvedStone, _ lighting: LightOptions, _ commands: any MTLCommandBuffer) {
    guard stone.lighting != lighting else { return }
    stone.lighting = lighting
    commands.run_pass(_light_pass, to: [stone.scene], reads: [stone.lattice, stone.body, _spectrum]) { encoder in
      encoder.set_options([lighting], at: 0)
    }
    commands.build_mips(stone.scene)
  }
}

private enum StoneError: Error {
  case NO_DEVICE, NO_MEMORY, NO_FUNCTION(String)
}

extension MTLDevice {
  fileprivate func make_pass(
    _ name: String, in library: any MTLLibrary, formats: [MTLPixelFormat]
  ) throws -> any MTLRenderPipelineState {
    guard let function = library.makeFunction(name: name) else { throw StoneError.NO_FUNCTION(name) }
    let descriptor = MTLRenderPipelineDescriptor()
    descriptor.label = name
    descriptor.vertexFunction = library.makeFunction(name: "cover_target")
    descriptor.fragmentFunction = function
    for (index, format) in formats.enumerated() { descriptor.colorAttachments[index].pixelFormat = format }
    return try makeRenderPipelineState(descriptor: descriptor)
  }

  fileprivate func make_target(_ width: Int, _ height: Int, has_mips: Bool) -> (any MTLTexture)? {
    let descriptor = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .rgba16Float, width: width, height: height, mipmapped: has_mips)
    descriptor.usage = [.renderTarget, .shaderRead]
    descriptor.storageMode = .private
    return makeTexture(descriptor: descriptor)
  }

  /// A row of texels with the color of each wavelength.
  fileprivate func make_spectrum() -> (any MTLTexture)? {
    let descriptor = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .rgba16Unorm, width: Spectrum.STEPS, height: 1, mipmapped: false)
    guard let texture = makeTexture(descriptor: descriptor) else { return nil }
    let texels = Spectrum.build_ramp().map { color in
      SIMD4<UInt16>(SIMD4(color, 1) * 65_535, rounding: .toNearestOrEven)
    }
    let area = MTLRegionMake2D(0, 0, Spectrum.STEPS, 1)
    let row_bytes = MemoryLayout<SIMD4<UInt16>>.stride * texels.count
    texture.replace(region: area, mipmapLevel: 0, withBytes: texels, bytesPerRow: row_bytes)
    return texture
  }
}

extension MTLCommandBuffer {
  /// Runs a fragment function for each texel of the targets.
  fileprivate func run_pass(
    _ pass: any MTLRenderPipelineState,
    to targets: [any MTLTexture],
    reads textures: [any MTLTexture],
    set_options: (any MTLRenderCommandEncoder) -> Void
  ) {
    let descriptor = MTLRenderPassDescriptor()
    for (index, target) in targets.enumerated() {
      descriptor.colorAttachments[index].texture = target
      descriptor.colorAttachments[index].loadAction = .dontCare
      descriptor.colorAttachments[index].storeAction = .store
    }
    guard let encoder = makeRenderCommandEncoder(descriptor: descriptor) else { return }
    encoder.setRenderPipelineState(pass)
    set_options(encoder)
    for (index, texture) in textures.enumerated() { encoder.setFragmentTexture(texture, index: index) }
    encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
    encoder.endEncoding()
  }

  fileprivate func build_mips(_ texture: any MTLTexture) {
    guard let encoder = makeBlitCommandEncoder() else { return }
    encoder.generateMipmaps(for: texture)
    encoder.endEncoding()
  }
}

extension MTLRenderCommandEncoder {
  fileprivate func set_options<Options>(_ options: [Options], at index: Int) {
    options.withUnsafeBytes { bytes in
      guard let start = bytes.baseAddress else { return }
      setFragmentBytes(start, length: bytes.count, index: index)
    }
  }
}
