// Geologica, a typeface with two axes: weight and sharpness. License: SIL Open Font License, see Fonts/OFL.txt.

import CoreText
import Foundation

@MainActor
enum Typeface {
  static let WEIGHT_AXIS: UInt32 = 0x7767_6874     // “wght” in ASCII
  static let SHARPNESS_AXIS: UInt32 = 0x5348_5250  // “SHRP” in ASCII

  static func make_font(size: CGFloat, weight: CGFloat, sharpness: CGFloat) -> CTFont {
    let axes = [WEIGHT_AXIS: weight, SHARPNESS_AXIS: sharpness]
    let attributes = [kCTFontVariationAttribute: axes] as CFDictionary
    return CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(_DESCRIPTOR, attributes), size, nil)
  }

  private static let _DESCRIPTOR: CTFontDescriptor = {
    let url = Bundle.module.url(forResource: "Geologica", withExtension: "ttf")!
    let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as! [CTFontDescriptor]
    return descriptors[0]
  }()
}
