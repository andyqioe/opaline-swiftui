import Opaline
import SwiftUI

struct CutRow: View {
  @Binding var cut: Cut
  let ask_remove: @MainActor () -> Void

  var body: some View {
    HStack(spacing: Space.CONTROL) {
      Toggle("\(cut.name) is set", isOn: $cut.is_set)
        .toggleStyle(CheckboxStyle())
        .labelStyle(.iconOnly)
      VStack(alignment: .leading, spacing: 0) {
        Text(cut.name).type_style(.LABEL)
        Text(cut.note).type_style(.NOTE).foregroundStyle(Palette.INK_SOFT)
      }
      .accessibilityElement(children: .combine)
      Spacer(minLength: 0)
      Badge(cut.is_set ? "Set" : "In work", mood: cut.is_set ? .GOOD : .WARN)
      Menu("Actions for \(cut.name)", systemImage: "ellipsis") { _actions }
        .labelStyle(.iconOnly)
        .buttonStyle(.bordered)
        .buttonBorderShape(.circle)
    }
    .padding(.vertical, Space.ICON)
    .swipeActions { _remove_button }
    .contextMenu { _actions }
  }

  @ViewBuilder private var _actions: some View {
    Toggle("The cut is set", systemImage: "checkmark", isOn: $cut.is_set)
    Divider()
    _remove_button
  }

  private var _remove_button: some View {
    Button("Remove the cut", systemImage: "trash", role: .destructive, action: ask_remove)
  }
}
