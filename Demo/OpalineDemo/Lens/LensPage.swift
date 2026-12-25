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
      // With a large text size, the page is higher than the screen. Then it scrolls.
      ViewThatFits(in: .vertical) {
        _page
        ScrollView { _page }
      }
      .stone_background()
      .toolbar { ThemeMenu() }
    }
    .sheet(isPresented: $_is_tuning) { TuneSheet() }
  }

  private var _page: some View {
    VStack(spacing: Space.PANE) {
      RoundLens(setup: _bench.lens, place: $_place)
        .frame(minHeight: _bench.lens.size, idealHeight: _bench.lens.size)
      _intro.fixedSize(horizontal: false, vertical: true)  // The lens gets the other part of the page.
    }
    .padding([.horizontal, .bottom], Space.FIELD)
  }

  private var _intro: some View {
    VStack(alignment: .leading, spacing: Space.FIELD) {
      Text("Hold it to the light")
        .type_style(.TITLE)
        .accessibilityAddTraits(.isHeader)
      Text("Metal draws the opal, and the glass bends its light. Tilt the phone, or move the lens across the vein.")
      ViewThatFits(in: .horizontal) {
        HStack(spacing: Space.CONTROL) { _buttons }
        VStack(alignment: .leading, spacing: Space.CONTROL) { _buttons }
      }
      .type_style(.LABEL)
      .buttonBorderShape(.capsule)
      .controlSize(.large)
    }
    .frame(maxWidth: 480, alignment: .leading)
    .pane()
  }

  @ViewBuilder private var _buttons: some View {
    Button("Tune the lens", systemImage: "slider.horizontal.3") {
      _place = RoundLens.ON_VEIN  // The sheet does not cover the lens there.
      _is_tuning = true
    }
    .buttonStyle(.borderedProminent)
    Button("See the cuts", action: open_cuts)
      .buttonStyle(.bordered)
      .tint(.primary)
  }
}
