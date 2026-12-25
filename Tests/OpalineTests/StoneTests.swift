import Metal
import Testing
import UIKit

@testable import Opaline

@MainActor
@Suite("Stone")
struct StoneTests {
  private static let _SIZE = CGSize(width: 160, height: 320)

  @Test("The light opal is bright, and the black opal is dark")
  func shows_both_opals() throws {
    let light = try _draw(tone: 1).find_mean()
    let black = try _draw(tone: 0).find_mean()
    #expect(light > 0.35)
    #expect(black < 0.25)
  }

  @Test("The same values give the same picture")
  func repeats_picture() throws {
    #expect(try _draw(tone: 1) == _draw(tone: 1))
  }

  @Test("The opal goes out of focus")
  func loses_focus() throws {
    let sharp = try _draw(focus: 1).find_detail()
    let soft = try _draw(focus: 0).find_detail()
    #expect(soft < 0.4 * sharp)
  }

  @Test("The angle of the light changes the fire")
  func follows_light() throws {
    #expect(try _draw(light: SIMD2(0.3, 0)) != _draw())
  }

  @Test("A lens changes the stone behind it, and not the stone far from it")
  func bends_light() throws {
    let lens = LensShape(frame: CGRect(x: 30, y: 30, width: 80, height: 80), corner_radius: 40, optics: LensOptics())
    let plain = try _draw()
    let bent = try _draw(lenses: [lens])
    #expect(plain.crop(rows: 0..<140) != bent.crop(rows: 0..<140))
    #expect(plain.crop(rows: 220..<320) == bent.crop(rows: 220..<320))
  }

  @Test("A stone at rest uses no GPU time")
  func rests() async throws {
    let renderer = try #require(StoneRenderer.SHARED)
    let window = UIWindow()
    window.frame = CGRect(origin: .zero, size: Self._SIZE)
    let view = StoneView()
    view.frame = window.bounds
    window.addSubview(view)
    window.isHidden = false
    let lighting = LightOptions(light: .zero, tone: 1)
    view.show_scene(StoneScene(lighting: lighting, focus: 1, blur: 1, lenses: []))
    try await Task.sleep(for: .seconds(1))
    let first_count = renderer.image_count
    view.show_scene(StoneScene(lighting: lighting, focus: 1, blur: 1, lenses: []))
    try await Task.sleep(for: .seconds(1))
    #expect(renderer.image_count == first_count)
    view.show_scene(StoneScene(lighting: lighting, focus: 0, blur: 1, lenses: []))
    try await Task.sleep(for: .seconds(1))
    #expect(renderer.image_count == first_count + 1)
  }

  private func _draw(
    tone: Float = 1, focus: Float = 1, light: SIMD2<Float> = .zero, lenses: [LensShape] = []
  ) throws -> Picture {
    let renderer = try #require(StoneRenderer.SHARED)
    let descriptor = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm, width: Int(Self._SIZE.width), height: Int(Self._SIZE.height), mipmapped: false)
    descriptor.usage = .renderTarget
    descriptor.storageMode = .shared
    let target = try #require(renderer.device.makeTexture(descriptor: descriptor))
    let image = StoneImage(
      size: Self._SIZE, scale: 1, lighting: LightOptions(light: light, tone: tone), focus: focus, blur: 1,
      glasses: lenses.map { lens in lens.make_glass(scale: 1) })
    let commands = try #require(renderer.draw_image(image, to: target))
    commands.commit()
    commands.waitUntilCompleted()
    return Picture(target)
  }
}

/// The pixels of a texture.
private struct Picture: Equatable {
  private let _width: Int
  private let _pixels: [SIMD4<UInt8>]

  init(_ texture: any MTLTexture) {
    var pixels = [SIMD4<UInt8>](repeating: .zero, count: texture.width * texture.height)
    let area = MTLRegionMake2D(0, 0, texture.width, texture.height)
    texture.getBytes(&pixels, bytesPerRow: 4 * texture.width, from: area, mipmapLevel: 0)
    self.init(width: texture.width, pixels: pixels)
  }

  private init(width: Int, pixels: [SIMD4<UInt8>]) {
    _width = width
    _pixels = pixels
  }

  func crop(rows: Range<Int>) -> Picture {
    Picture(width: _width, pixels: Array(_pixels[(rows.lowerBound * _width)..<(rows.upperBound * _width)]))
  }

  /// The mean brightness, from 0 to 1.
  func find_mean() -> Double {
    _pixels.reduce(0) { total, pixel in total + Self._read_level(pixel) } / Double(_pixels.count)
  }

  /// The mean difference between a pixel and the next pixel.
  func find_detail() -> Double {
    let levels = _pixels.map(Self._read_level)
    let gaps = zip(levels, levels.dropFirst()).map { level, next in abs(level - next) }
    return gaps.reduce(0, +) / Double(gaps.count)
  }

  private static func _read_level(_ pixel: SIMD4<UInt8>) -> Double {
    (Double(pixel.x) + Double(pixel.y) + Double(pixel.z)) / (3 * 255)
  }
}
