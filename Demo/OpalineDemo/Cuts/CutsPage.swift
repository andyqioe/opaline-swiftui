import Opaline
import SwiftUI

/// A small app: a list of cuts, a form that adds a cut, and an alert that removes one.
struct CutsPage: View {
  @Environment(Bench.self) private var _bench
  @State private var _is_adding = false
  @State private var _is_asking = false
  @State private var _old_cut: Cut?  // The cut that the alert asks about.
  @State private var _message: ToastMessage?

  var body: some View {
    NavigationStack {
      ScrollView { _list }
        .toast($_message)
        .stone_background(is_focused: !_is_asking)
        .toolbar {
          ToolbarItem(placement: .topBarTrailing) { ThemeMenu() }
          ToolbarSpacer(.fixed, placement: .topBarTrailing)
          ToolbarItem(placement: .topBarTrailing) {
            Button("Add a cut", systemImage: "plus") { _is_adding = true }
          }
        }
    }
    .sheet(isPresented: $_is_adding) { CutForm(add_cut: _add_cut) }
    .alert("Remove this cut?", isPresented: $_is_asking, presenting: _old_cut) { cut in
      Button("Keep it", role: .cancel) {}
      Button("Remove", role: .destructive) { _remove_cut(cut) }
    } message: { cut in
      Text("This removes “\(cut.name)” from the list. You can undo it for 8 seconds.")
    }
  }

  private var _list: some View {
    @Bindable var bench = _bench
    let set_count = bench.cuts.count(where: \.is_set)
    return VStack(alignment: .leading, spacing: Space.LABEL) {
      Text("Cutting list").type_style(.TITLE).accessibilityAddTraits(.isHeader)
      ProgressView(
        "\(set_count) of \(bench.cuts.count) set", value: Double(set_count), total: Double(max(1, bench.cuts.count)))
        .type_style(.NOTE)
      ForEach($bench.cuts) { $cut in
        if cut.id != bench.cuts.first?.id { Divider() }
        CutRow(cut: $cut) {
          _old_cut = cut
          _is_asking = true
        }
      }
      if bench.cuts.isEmpty { Text("The list is empty. Add a cut.") }
    }
    .frame(maxWidth: 560)
    .pane()
    .padding(Space.FIELD)
  }

  private func _add_cut(_ cut: Cut) {
    withAnimation { _bench.cuts.append(cut) }
    _message = ToastMessage("The cut is saved.")
  }

  private func _remove_cut(_ cut: Cut) {
    let old_cuts = _bench.cuts
    withAnimation { _bench.cuts.removeAll { other in other.id == cut.id } }
    _message = ToastMessage("“\(cut.name)” is removed.", action_label: "Undo") {
      withAnimation { _bench.cuts = old_cuts }
    }
  }
}
