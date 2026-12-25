import Testing

@testable import Opaline

@Suite("Spectrum")
struct SpectrumTests {
  @Test("Each wavelength has its color", arguments: [
    (460, SIMD3<Float>(0, 0, 1)), (532, SIMD3<Float>(0, 1, 0)), (640, SIMD3<Float>(1, 0, 0)),
  ])
  func finds_color(wavelength_nm: Float, main_color: SIMD3<Float>) {
    let color = Spectrum.find_color(wavelength_nm)
    #expect((color * main_color).sum() == color.max())
  }

  @Test("Light outside the visible range is black")
  func ends_dark() {
    #expect(Spectrum.find_color(400).max() < 0.01)
    #expect(Spectrum.find_color(718).max() < 0.01)
  }

  @Test("No channel is outside the range of a display")
  func stays_in_gamut() {
    let ramp = Spectrum.build_ramp()
    #expect(ramp.count == Spectrum.STEPS)
    #expect(ramp.allSatisfy { color in color.min() >= 0 && color.max() <= 1.0001 })
  }
}
