import Opaline
import SwiftUI

/// The sheet that adds one cut to the list.
struct CutForm: View {
  let add_cut: (Cut) -> Void

  private enum Entry { case NAME, WEIGHT }

  @Environment(\.dismiss) private var _dismiss
  @FocusState private var _entry: Entry?
  @State private var _name = ""
  @State private var _weight_ct: Double?
  @State private var _origin = Cut.ORIGINS[0]
  @State private var _is_set = false
  @State private var _is_sent = false

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(spacing: Space.FIELD) {
          Field("Name", error: _is_sent && !_has_name ? "Enter a name, for example Blue ridge 8." : nil) {
            TextField("Name", text: $_name, prompt: Text("Blue ridge 8")).focused($_entry, equals: .NAME)
          }
          Field(
            "Weight", note: "Enter a number, for example 4.20.",
            error: _is_sent && !_has_weight ? "Enter a number above 0, for example 4.20." : nil
          ) {
            HStack {
              TextField("Weight", value: $_weight_ct, format: .number, prompt: Text("4.20"))
                .keyboardType(.decimalPad)
                .focused($_entry, equals: .WEIGHT)
              Text("ct").foregroundStyle(Palette.INK_SOFT).accessibilityHidden(true)
            }
          }
          Field("Origin") { Combobox("Origin", text: $_origin, values: Cut.ORIGINS) }
          Toggle("The cut is set", isOn: $_is_set).type_style(.LABEL)
        }
        .padding(.horizontal, Space.PANE)
      }
      .scrollBounceBehavior(.basedOnSize)
      .sheet_title("New cut")
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel", role: .close) { _dismiss() }.type_style(.LABEL)
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Add the cut", role: .confirm, action: _send_cut).type_style(.LABEL)
        }
      }
    }
    .presentationDetents([.medium, .large])
  }

  private var _has_name: Bool { !_name.trimmingCharacters(in: .whitespaces).isEmpty }
  private var _has_weight: Bool { (_weight_ct ?? 0) > 0 }

  /// The first field with an error gets the keyboard.
  private func _send_cut() {
    _is_sent = true
    guard _has_name else {
      _entry = .NAME
      return
    }
    guard let weight_ct = _weight_ct, _has_weight else {
      _entry = .WEIGHT
      return
    }
    add_cut(Cut(name: _name, weight_ct: weight_ct, origin: _origin, is_set: _is_set))
    _dismiss()
  }
}
