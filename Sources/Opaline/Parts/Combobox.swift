import SwiftUI

/// A text field with a menu of values. A person can also type a value that is not in the menu.
public struct Combobox: View {
  private let _title: LocalizedStringKey
  private let _values: [String]
  @Binding private var _text: String

  public init(_ title: LocalizedStringKey, text: Binding<String>, values: [String]) {
    _title = title
    __text = text
    _values = values
  }

  public var body: some View {
    HStack(spacing: Space.LABEL) {
      TextField(_title, text: $_text).accessibilityLabel(_title)
      Menu {
        ForEach(_values, id: \.self) { value in
          Button(value) { _text = value }
        }
      } label: {
        Image(systemName: "chevron.up.chevron.down").foregroundStyle(Palette.INK_SOFT).frame(width: 44, height: 44)
      }
      .accessibilityLabel(_title)
    }
  }
}
