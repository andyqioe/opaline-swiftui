import SwiftUI

/// A label, a control, and one line of help or an error below it.
///
/// VoiceOver reads the title of the control, so give the control the same words as the label.
public struct Field<Control: View>: View {
  private let _label: LocalizedStringKey
  private let _note: LocalizedStringKey?
  private let _error: LocalizedStringKey?
  private let _control: Control

  /// - Parameter error: Tell how to correct the value. It replaces the note.
  public init(
    _ label: LocalizedStringKey,
    note: LocalizedStringKey? = nil,
    error: LocalizedStringKey? = nil,
    @ViewBuilder control: () -> Control
  ) {
    _label = label
    _note = note
    _error = error
    _control = control()
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: Space.LABEL) {
      Text(_label).type_style(.LABEL).accessibilityHidden(true)
      _control
        .accessibilityHint(_error ?? _note ?? "")
        .padding(.horizontal, Space.FIELD)
        .frame(minHeight: 44)
        .background(Palette.FIELD, in: .capsule)
        .overlay { Capsule().strokeBorder(_error == nil ? Palette.LINE : Palette.BAD) }
      _hint.type_style(.NOTE)
    }
  }

  @ViewBuilder private var _hint: some View {
    if let _error {
      Label(_error, systemImage: "exclamationmark.triangle").foregroundStyle(Palette.BAD)
    } else if let _note {
      Text(_note).foregroundStyle(Palette.INK_SOFT)
    }
  }
}
