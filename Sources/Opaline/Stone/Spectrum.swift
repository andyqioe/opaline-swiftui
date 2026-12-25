// Converts a wavelength of light to a color that a display can show.
// Color matching functions: Wyman, Sloan and Shirley, JCGT 2(2), 2013, table 1.

import Foundation

enum Spectrum {
  // optics.h has the same two wavelengths.
  static let START_NM: Float = 380
  static let END_NM: Float = 720
  static let STEPS = 256

  /// Linear sRGB color of one wavelength. The largest channel is 1 in the middle of the spectrum.
  static func find_color(_ wavelength_nm: Float) -> SIMD3<Float> {
    let color = _convert_xyz(_blend_band(wavelength_nm))
    // A pure spectral color is outside the display gamut. White light moves it to the edge.
    let white = max(0, -color.min())
    let peak = color.max() + white
    let level = _ease(420, 468, wavelength_nm) * (1 - _ease(660, 715, wavelength_nm))
    return (color + white) * (level / peak)
  }

  /// The colors from the shortest wavelength to the longest.
  static func build_ramp() -> [SIMD3<Float>] {
    (0..<STEPS).map { index in
      let place = (Float(index) + 0.5) / Float(STEPS)
      return find_color(START_NM + place * (END_NM - START_NM))
    }
  }

  private struct Lobe {
    let height: Float
    let peak_nm: Float
    let rise: Float
    let fall: Float

    func find_height(_ wavelength_nm: Float) -> Float {
      let offset = wavelength_nm - peak_nm
      let scaled = offset * (offset < 0 ? rise : fall)
      return height * exp(-0.5 * scaled * scaled)
    }
  }

  private static let _LOBES_X = [
    Lobe(height: 0.362, peak_nm: 442.0, rise: 0.0624, fall: 0.0374),
    Lobe(height: 1.056, peak_nm: 599.8, rise: 0.0264, fall: 0.0323),
    Lobe(height: -0.065, peak_nm: 501.1, rise: 0.0490, fall: 0.0382),
  ]
  private static let _LOBES_Y = [
    Lobe(height: 0.821, peak_nm: 568.8, rise: 0.0213, fall: 0.0247),
    Lobe(height: 0.286, peak_nm: 530.9, rise: 0.0613, fall: 0.0322),
  ]
  private static let _LOBES_Z = [
    Lobe(height: 1.217, peak_nm: 437.0, rise: 0.0845, fall: 0.0278),
    Lobe(height: 0.681, peak_nm: 459.0, rise: 0.0385, fall: 0.0725),
  ]

  // A crystal domain in opal is small, so it reflects a band and not one line.
  private static let _BAND_NM: Float = 14
  private static let _BAND_STEP_NM: Float = 4

  private static func _sum_lobes(_ lobes: [Lobe], _ wavelength_nm: Float) -> Float {
    lobes.reduce(0) { total, lobe in total + lobe.find_height(wavelength_nm) }
  }

  private static func _match_color(_ wavelength_nm: Float) -> SIMD3<Float> {
    SIMD3(_sum_lobes(_LOBES_X, wavelength_nm), _sum_lobes(_LOBES_Y, wavelength_nm), _sum_lobes(_LOBES_Z, wavelength_nm))
  }

  private static func _blend_band(_ center_nm: Float) -> SIMD3<Float> {
    stride(from: -3 * _BAND_NM, through: 3 * _BAND_NM, by: _BAND_STEP_NM).reduce(.zero) { total, offset in
      let share = offset / _BAND_NM
      return total + exp(-0.5 * share * share) * _match_color(center_nm + offset)
    }
  }

  private static func _convert_xyz(_ xyz: SIMD3<Float>) -> SIMD3<Float> {
    xyz.x * SIMD3(3.2404542, -0.9692660, 0.0556434)
      + xyz.y * SIMD3(-1.5371385, 1.8760108, -0.2040259)
      + xyz.z * SIMD3(-0.4985314, 0.0415560, 1.0572252)
  }

  private static func _ease(_ start: Float, _ end: Float, _ value: Float) -> Float {
    let place = min(max((value - start) / (end - start), 0), 1)
    return place * place * (3 - 2 * place)
  }
}
