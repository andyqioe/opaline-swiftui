// The switch, the checkbox and the radio group. SwiftUI has a checkbox and a radio group only on the Mac.

import SwiftUI

/// Shows a `Toggle` as a checkbox.
public struct CheckboxStyle: ToggleStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    let icon = configuration.isOn ? "checkmark.square.fill" : "square"
    Button {
      configuration.isOn.toggle()
    } label: {
      MarkedLabel(icon: icon, is_on: configuration.isOn) { configuration.label }
    }
    .buttonStyle(.plain)
    .accessibilityRepresentation {
      Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch).labelsHidden()
    }
  }
}

/// Selects one value from a short list.
public struct RadioGroup<Value: Hashable, ValueLabel: View>: View {
  private let _title: LocalizedStringKey
  private let _values: [Value]
  private let _make_label: (Value) -> ValueLabel
  @Binding private var _selection: Value

  public init(
    _ title: LocalizedStringKey, selection: Binding<Value>, values: [Value],
    @ViewBuilder label: @escaping (Value) -> ValueLabel
  ) {
    _title = title
    __selection = selection
    _values = values
    _make_label = label
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(_title).type_style(.LABEL).accessibilityHidden(true)
      ForEach(_values, id: \.self) { value in _show_value(value) }
    }
    .accessibilityElement(children: .contain)
    .accessibilityLabel(_title)
  }

  private func _show_value(_ value: Value) -> some View {
    let is_selected = value == _selection
    let icon = is_selected ? "largecircle.fill.circle" : "circle"
    return Button {
      _selection = value
    } label: {
      MarkedLabel(icon: icon, is_on: is_selected) { _make_label(value) }
    }
    .buttonStyle(.plain)
    .accessibilityAddTraits(is_selected ? .isSelected : [])
  }
}

/// Gives a switch the accent color of the app. Without it, a switch is green.
struct AccentSwitchStyle: ToggleStyle {
  func makeBody(configuration: Configuration) -> some View {
    Toggle(configuration).tint(.accentColor)
  }
}

/// A label with a mark before it. The mark has the accent color when it is on.
private struct MarkedLabel<Content: View>: View {
  let icon: String
  let is_on: Bool
  @ViewBuilder let content: Content

  var body: some View {
    Label {
      content
    } icon: {
      Image(systemName: icon)
        .font(.title2)
        .foregroundStyle(is_on ? Color.accentColor : Palette.INK_SOFT)
        .contentTransition(.symbolEffect(.replace))
    }
    .frame(minWidth: 44, minHeight: 44, alignment: .leading)
    .contentShape(.rect)
  }
}
