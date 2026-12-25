import Opaline
import SwiftUI

/// The first page: a round lens on the opal, and the tools that change its glass.
struct LensPage: View {
  let open_cuts: @MainActor () -> Void

  @Environment(Bench.self) private var _bench
  @State private var _is_tuning = false
  @State private var _place = RoundLens.ON_VEIN

  var body: some View {
    NavigationStack {
      VStack(spacing: Space.PANE) {
        RoundLens(setup: _bench.lens, place: $_place)
        _intro
      }
      .padding([.horizontal, .bottom], Space.FIELD)
      .stone_background()
      .toolbar { ThemeMenu() }
    }
    .sheet(isPresented: $_is_tuning) { TuneSheet() }
  }

  private var _intro: some View {
    VStack(alignment: .leading, spacing: Space.FIELD) {
      Text("Hold it to the light")
        .type_style(.TITLE)
        .accessibilityAddTraits(.isHeader)
      Text("Metal draws the opal, and the glass bends its light. Tilt the phone, or move the lens across the vein.")
      HStack(spacing: Space.CONTROL) {
        Button("Tune the lens", systemImage: "slider.horizontal.3") {
          _place = RoundLens.ON_VEIN  // The sheet does not cover the lens there.
          _is_tuning = true
        }
        .buttonStyle(.borderedProminent)
        Button("See the cuts", action: open_cuts)
          .buttonStyle(.bordered)
      }
      .type_style(.LABEL)
      .buttonBorderShape(.capsule)
      .controlSize(.large)
    }
    .frame(maxWidth: 480, alignment: .leading)
    .pane()
  }
}
