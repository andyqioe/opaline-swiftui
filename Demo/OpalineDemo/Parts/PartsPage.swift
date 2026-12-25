import Opaline
import SwiftUI

/// All parts, in one pane for each group. The search field filters them.
struct PartsPage: View {
  @State private var _query = ""

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(spacing: Space.PANE) {
          ForEach(Part.Group.allCases) { group in _show_group(group) }
          if _found_parts.isEmpty { Text("No part has this name.").pane() }
        }
        .frame(maxWidth: 560)
        .padding(Space.FIELD)
      }
      .stone_background()
      .toolbar { ThemeMenu() }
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
      VStack(alignment: .leading, spacing: Space.ICON) {
        Text(group.rawValue).type_style(.HEADING).accessibilityAddTraits(.isHeader)
        ForEach(parts) { part in
          Divider()
          PartLink(part: part)
        }
      }
      .pane()
    }
  }
}

private struct PartLink: View {
  let part: Part

  var body: some View {
    NavigationLink(value: part) {
      HStack {
        Label(part.facts.title, systemImage: part.facts.icon).labelReservedIconWidth(28)
        Spacer()
        Image(systemName: "chevron.forward").foregroundStyle(Palette.INK_SOFT)
      }
      .type_style(.LABEL)
      .frame(minHeight: 44)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
  }
}

/// One part on the opal, and one line that tells when to use it.
private struct PartPage: View {
  let part: Part
  @State private var _is_asking = false

  var body: some View {
    VStack(spacing: Space.PANE) {
      PartSample(part: part, is_asking: $_is_asking)
        .frame(maxWidth: 420, maxHeight: .infinity)
      VStack(alignment: .leading, spacing: Space.LABEL) {
        Text(part.facts.title).type_style(.HEADING).accessibilityAddTraits(.isHeader)
        Text(part.facts.note)
      }
      .frame(maxWidth: 420, alignment: .leading)
      .pane()
      .fixedSize(horizontal: false, vertical: true)
    }
    .padding([.horizontal, .bottom], Space.FIELD)
    .stone_background(is_focused: !_is_asking)
    .toolbar { ThemeMenu() }
  }
}
