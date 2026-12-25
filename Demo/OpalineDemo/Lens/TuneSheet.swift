import Opaline
import SwiftUI

/// The sheet with one slider for each property of the lens. The lens above it changes at the same time.
struct TuneSheet: View {
  @Environment(Bench.self) private var _bench
  @Environment(\.dismiss) private var _dismiss

  var body: some View {
    @Bindable var bench = _bench
    NavigationStack {
      ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: Space.PANE)], spacing: Space.PANE) {
          ForEach(Knob.ALL) { knob in
            LabeledSlider(
              label: knob.label, text: knob.format(bench.lens),
              value: $bench.lens[dynamicMember: knob.path], range: knob.range)
          }
        }
        .padding(.horizontal, Space.PANE)
      }
      .scrollBounceBehavior(.basedOnSize)
      .sheet_title("Tune the lens")
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Reset") { withAnimation { bench.lens = LensSetup() } }
            .type_style(.LABEL)
            .disabled(bench.lens == LensSetup())
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Done", role: .confirm) { _dismiss() }.type_style(.LABEL)
        }
      }
    }
    .presentationDetents([.height(320), .large])
    .presentationBackgroundInteraction(.enabled(upThrough: .height(320)))
  }
}

private struct Knob: Identifiable {
  let label: LocalizedStringKey
  let range: ClosedRange<Double>
  let digit_count: Int
  let path: WritableKeyPath<LensSetup, Double> & Sendable

  var id: WritableKeyPath<LensSetup, Double> { path }

  func format(_ lens: LensSetup) -> String {
    lens[keyPath: path].formatted(.number.precision(.fractionLength(digit_count)))
  }

  @MainActor static let ALL = [
    Knob(label: "Size", range: 96...320, digit_count: 0, path: \.size),
    Knob(label: "Zoom", range: 1...2, digit_count: 2, path: \.optics.zoom),
    Knob(label: "Bend", range: -1...2, digit_count: 2, path: \.optics.bend),
    Knob(label: "Depth", range: 0.1...1, digit_count: 2, path: \.optics.depth),
    Knob(label: "Dispersion", range: 0...4, digit_count: 1, path: \.optics.dispersion),
    Knob(label: "Frost", range: 0...12, digit_count: 1, path: \.optics.frost),
  ]
}
