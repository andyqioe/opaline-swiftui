import Opaline
import SwiftUI

/// The list of all parts. The search field filters it.
struct PartsPage: View {
  @State private var _query = ""

  var body: some View {
    NavigationStack {
      List {
        ForEach(Part.Group.allCases) { group in _show_group(group) }
      }
      .scrollContentBackground(.hidden)
      .overlay { if _found_parts.isEmpty { Text("No part has this name.").pane() } }
      .stone_background()
      .navigationTitle("Parts")
      .searchable(text: $_query, prompt: "Search the parts")
      .navigationDestination(for: Part.self) { part in PartPage(part: part) }
    }
  }

  private var _found_parts: [Part] {
    guard !_query.isEmpty else { return Part.allCases }
    return Part.allCases.filter { part in part.facts.title.localizedStandardContains(_query) }
  }

  @ViewBuilder private func _show_group(_ group: Part.Group) -> some View {
    let parts = _found_parts.filter { part in part.facts.group == group }
    if !parts.isEmpty {
      Section(group.rawValue) {
        ForEach(parts) { part in
          NavigationLink(value: part) { Label(part.facts.title, systemImage: part.facts.icon) }
        }
      }
      .listRowBackground(Rectangle().fill(.ultraThinMaterial))
      .listRowSeparatorTint(Palette.LINE)
    }
  }
}

/// One part on the opal, and one line that tells when to use it.
private struct PartPage: View {
  let part: Part
  @State private var _is_focused = true

  var body: some View {
    VStack(spacing: Space.PANE) {
      PartSample(part: part, is_focused: $_is_focused)
        .frame(maxWidth: 420, maxHeight: .infinity)
      Text(part.facts.note)
        .frame(maxWidth: 420, alignment: .leading)
        .pane()
    }
    .padding([.horizontal, .bottom], Space.FIELD)
    .stone_background(is_focused: _is_focused)
    .navigationTitle(part.facts.title)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { ThemeMenu() }
  }
}
