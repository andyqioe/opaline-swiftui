import Opaline
import SwiftUI

/// A small app: a list of cuts, a form that adds a cut, and an alert that removes one.
struct CutsPage: View {
  @Environment(Bench.self) private var _bench
  @State private var _is_adding = false
  @State private var _old_cut: Cut?  // The cut that the alert asks about.
  @State private var _message: ToastMessage?

  var body: some View {
    @Bindable var bench = _bench
    NavigationStack {
      List {
        Section {
          ForEach($bench.cuts) { $cut in
            CutRow(cut: $cut) { _old_cut = cut }
          }
        } header: {
          ProgressView(value: Double(_set_count), total: Double(max(1, bench.cuts.count)))
            .accessibilityLabel("Cuts that are set")
            .padding(.bottom, Space.LABEL)
        }
        .listRowBackground(Rectangle().fill(.ultraThinMaterial))
        .listRowSeparatorTint(Palette.LINE)
      }
      .scrollContentBackground(.hidden)
      .overlay { if bench.cuts.isEmpty { _empty_note } }
      .toast($_message)
      .stone_background(is_focused: _old_cut == nil)
      .navigationTitle("Cutting list")
      .navigationSubtitle("\(_set_count) of \(bench.cuts.count) set")
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) { ThemeMenu() }
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
        ToolbarItem(placement: .topBarTrailing) {
          Button("Add a cut", systemImage: "plus") { _is_adding = true }
        }
      }
    }
    .sheet(isPresented: $_is_adding) { CutForm(add_cut: _add_cut) }
    .alert("Remove this cut?", isPresented: _is_asking, presenting: _old_cut) { cut in
      Button("Keep it", role: .cancel) {}
      Button("Remove", role: .destructive) { _remove_cut(cut) }
    } message: { cut in
      Text("This removes “\(cut.name)” from the list. You can undo it for 8 seconds.")
    }
  }

  private var _set_count: Int { _bench.cuts.count(where: \.is_set) }

  private var _is_asking: Binding<Bool> {
    Binding { _old_cut != nil } set: { is_asking in if !is_asking { _old_cut = nil } }
  }

  private var _empty_note: some View {
    Text("The list is empty. Add a cut.").pane()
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
