import Opaline
import SwiftUI

struct CutRow: View {
  @Binding var cut: Cut
  let ask_remove: @MainActor () -> Void

  var body: some View {
    HStack(spacing: 0) {
      Toggle("\(cut.name) is set", isOn: $cut.is_set)
        .toggleStyle(CheckboxStyle())
        .labelStyle(.iconOnly)
      VStack(alignment: .leading, spacing: 0) {
        Text(cut.name).type_style(.LABEL)
        Text(cut.note).type_style(.NOTE).foregroundStyle(Palette.INK_SOFT)
      }
      .accessibilityElement(children: .combine)
      Spacer(minLength: Space.LABEL)
      Badge(cut.is_set ? "Set" : "In work", mood: cut.is_set ? .GOOD : .WARN)
      Menu {
        _actions
      } label: {
        Image(systemName: "ellipsis").frame(width: 44, height: 44).contentShape(.rect)
      }
      .accessibilityLabel("Actions for \(cut.name)")
    }
    .contextMenu { _actions }
  }

  @ViewBuilder private var _actions: some View {
    Toggle("The cut is set", systemImage: "checkmark", isOn: $cut.is_set)
    Divider()
    Button("Remove the cut", systemImage: "trash", role: .destructive, action: ask_remove)
  }
}
