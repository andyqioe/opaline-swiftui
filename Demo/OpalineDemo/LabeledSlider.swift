import Opaline
import SwiftUI

/// A slider with its name and its value above it.
struct LabeledSlider: View {
  let label: LocalizedStringKey
  let text: String  // The value, as a person reads it.
  @Binding var value: Double
  let range: ClosedRange<Double>

  var body: some View {
    VStack(spacing: Space.ICON) {
      HStack {
        Text(label)
        Spacer()
        Text(text).monospacedDigit().foregroundStyle(Palette.INK_SOFT)
      }
      .type_style(.LABEL)
      .accessibilityHidden(true)
      Slider(value: $value, in: range) { Text(label) }.accessibilityValue(text)
    }
  }
}
