import Opaline
import SwiftUI

struct CutRow: View {
  @Bindable var cut: Cut
  let ask_remove: @MainActor () -> Void

  @Environment(\.dynamicTypeSize) private var _text_size

  var body: some View {
    HStack(spacing: Space.ICON) {
      Toggle("\(cut.name) is set", isOn: $cut.is_set)
        .toggleStyle(CheckboxStyle())
        .labelStyle(.iconOnly)
      _layout {
        VStack(alignment: .leading, spacing: 0) {
          Text(cut.name).type_style(.LABEL)
          Text(cut.note).type_style(.NOTE).foregroundStyle(Palette.INK_SOFT)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        Badge(cut.is_set ? "Set" : "In work", mood: cut.is_set ? .GOOD : .WARN)
      }
      Menu {
        _actions
      } label: {
        Image(systemName: "ellipsis").foregroundStyle(Palette.INK_SOFT).frame(width: 44, height: 44).contentShape(.rect)
      }
      .accessibilityLabel("Actions for \(cut.name)")
    }
    .contextMenu { _actions }
  }

  /// With a very large text size, the badge goes below the name.
  private var _layout: AnyLayout {
    guard _text_size.isAccessibilitySize else { return AnyLayout(HStackLayout(spacing: Space.LABEL)) }
    return AnyLayout(VStackLayout(alignment: .leading, spacing: Space.LABEL))
  }

  @ViewBuilder private var _actions: some View {
    let icon = cut.is_set ? "arrow.uturn.backward" : "checkmark"
    Button(cut.is_set ? "Continue the work" : "Set the cut", systemImage: icon) { cut.is_set.toggle() }
    Divider()
    Button("Remove the cut", systemImage: "trash", role: .destructive, action: ask_remove)
  }
}
