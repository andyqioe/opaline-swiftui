import SwiftUI

/// Shows a `Toggle` as a checkbox. SwiftUI has this style only on the Mac.
public struct CheckboxStyle: ToggleStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    Button {
      configuration.isOn.toggle()
    } label: {
      Label {
        configuration.label
      } icon: {
        Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
          .font(.title2)
          .foregroundStyle(configuration.isOn ? Palette.ACCENT : Palette.INK_SOFT)
          .contentTransition(.symbolEffect(.replace))
      }
    }
    .buttonStyle(.plain)
    .accessibilityRepresentation {
      Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
    }
  }
}
