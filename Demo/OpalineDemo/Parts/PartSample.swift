import Opaline
import SwiftUI

/// Shows one part with values that a person can change.
struct PartSample: View {
  let part: Part
  @Binding var is_asking: Bool  // True while an alert is open.

  var body: some View {
    switch part {
    case .BUTTON: ButtonSample()
    case .MENU: MenuSample()
    case .ALERT: AlertSample(is_asking: $is_asking)
    case .SWITCH: SwitchSample()
    case .CHECKBOX: CheckboxSample()
    case .SEGMENTS: SegmentsSample()
    case .RADIO_GROUP: RadioSample()
    case .SLIDER: SliderSample()
    case .STEPPER: StepperSample()
    case .FIELD: FieldSample()
    case .COMBOBOX: ComboboxSample()
    case .BADGE: BadgeSample()
    case .PROGRESS: ProgressSample()
    case .TOAST: ToastSample()
    case .PANE: PaneSample()
    case .LENS: LensSample()
    }
  }
}

private struct ButtonSample: View {
  var body: some View {
    GlassEffectContainer {
      VStack(spacing: Space.FIELD) {
        Button("Save the cut", systemImage: "checkmark") {}.buttonStyle(.glassProminent)
        Button("Add a cut", systemImage: "plus") {}.buttonStyle(.glass)
        Button("Remove", systemImage: "trash", role: .destructive) {}.buttonStyle(.glassProminent).tint(Palette.REMOVE)
        Button("Turn the stone", systemImage: "arrow.clockwise") {}
          .buttonStyle(.glass)
          .buttonBorderShape(.circle)
          .labelStyle(.iconOnly)
      }
    }
    .controlSize(.large)
    .type_style(.LABEL)
  }
}

private struct MenuSample: View {
  @State private var _has_weight = true

  var body: some View {
    VStack(spacing: Space.PANE) {
      Text(_has_weight ? "Blue ridge 7, 4.20 ct" : "Blue ridge 7").type_style(.HEADING).pane().contextMenu { _items }
      Menu("Actions", systemImage: "ellipsis") { _items }.buttonStyle(.glass).controlSize(.large)
    }
  }

  @ViewBuilder private var _items: some View {
    Toggle("Show the weight", isOn: $_has_weight)
    Button("Copy the name", systemImage: "document.on.document") {}
    Divider()
    Button("Remove the cut", systemImage: "trash", role: .destructive) {}
  }
}

private struct AlertSample: View {
  @Binding var is_asking: Bool

  var body: some View {
    Button("Remove this cut", systemImage: "trash") { is_asking = true }
      .buttonStyle(.glass)
      .controlSize(.large)
      .alert("Remove this cut?", isPresented: $is_asking) {
        Button("Keep it", role: .cancel) {}
        Button("Remove", role: .destructive) {}
      } message: {
        Text("This removes “Blue ridge 7” from the list.")
      }
  }
}

private struct SwitchSample: View {
  @State private var _probe = Probe()

  var body: some View {
    @Bindable var probe = _probe
    VStack {
      ForEach($probe.items) { $item in Toggle(item.name, isOn: $item.is_on) }
      Button("Remove the last") { withAnimation { _ = probe.items.removeLast() } }
    }
    .toggleStyle(.switch)
    .pane()
  }
}

private struct CheckboxSample: View {
  @State private var _probe = Probe()

  var body: some View {
    @Bindable var probe = _probe
    VStack {
      ForEach($probe.items) { $item in Toggle(item.name, isOn: $item.is_on) }
      Button("Remove the last") { withAnimation { _ = probe.items.removeLast() } }
    }
    .toggleStyle(CheckboxStyle())
    .pane()
  }
}

private struct SegmentsSample: View {
  private enum Shape: String, CaseIterable { case OVAL = "Oval", ROUND = "Round", PEAR = "Pear" }

  @State private var _shape = Shape.OVAL

  var body: some View {
    Picker("Shape of the cut", selection: $_shape) {
      ForEach(Shape.allCases, id: \.self) { shape in Text(shape.rawValue) }
    }
    .pickerStyle(.segmented)
    .controlSize(.large)
    .pane()
  }
}

private struct RadioSample: View {
  @State private var _origin = Cut.ORIGINS[0]

  var body: some View {
    RadioGroup("Origin", selection: $_origin, values: Cut.ORIGINS) { origin in Text(origin) }
      .frame(maxWidth: .infinity, alignment: .leading)
      .pane()
  }
}

private struct SliderSample: View {
  @State private var _probe = Probe()

  var body: some View {
    @Bindable var probe = _probe
    VStack {
      ForEach($probe.items) { $item in Text(item.name).contextMenu { Toggle("On", isOn: $item.is_on) } }
      Button("Remove the last") { withAnimation { _ = probe.items.removeLast() } }
    }
    .type_style(.LABEL)
    .pane()
  }
}

private struct StepperSample: View {
  @State private var _probe = Probe()

  var body: some View {
    @Bindable var probe = _probe
    VStack {
      ForEach($probe.items) { $item in ProbeRow(item: $item) }
      Button("Remove the last") { withAnimation { _ = probe.items.removeLast() } }
    }
    .type_style(.LABEL)
    .pane()
  }
}

private struct FieldSample: View {
  @State private var _name = "Blue ridge 7"
  @State private var _weight = "heavy"

  var body: some View {
    VStack(spacing: Space.FIELD) {
      Field("Name", note: "Use a maximum of 40 letters.") { TextField("Name", text: $_name) }
      Field("Weight", error: Double(_weight) == nil ? "Enter a number, for example 4.20." : nil) {
        TextField("Weight", text: $_weight).keyboardType(.decimalPad)
      }
    }
    .pane()
  }
}

private struct ComboboxSample: View {
  @State private var _origin = "Wollo"

  var body: some View {
    Field("Origin", note: "Select an origin, or enter a new one.") {
      Combobox("Origin", text: $_origin, values: Cut.ORIGINS)
    }
    .pane()
  }
}

private struct BadgeSample: View {
  var body: some View {
    HStack(spacing: Space.CONTROL) {
      Badge("Set", mood: .GOOD)
      Badge("In work", mood: .WARN)
      Badge("Broken", mood: .BAD)
    }
    .pane()
  }
}

private struct ProgressSample: View {
  var body: some View {
    VStack(spacing: Space.PANE) {
      ProgressView("2 of 3 cuts are set", value: 2, total: 3)
      ProgressView().controlSize(.large)
    }
    .type_style(.LABEL)
    .pane()
  }
}

private struct ToastSample: View {
  @State private var _message: ToastMessage?

  var body: some View {
    Button("Remove a cut", systemImage: "trash") {
      _message = ToastMessage("“Blue ridge 7” is removed.", action_label: "Undo") {}
    }
    .buttonStyle(.glass)
    .controlSize(.large)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .toast($_message)
  }
}

private struct PaneSample: View {
  var body: some View {
    VStack(spacing: Space.PANE) {
      VStack(alignment: .leading, spacing: Space.LABEL) {
        Text("Cut from the vein").type_style(.HEADING)
        Text("The stone does not move. The light moves, and the fire changes color.")
      }
      .pane()
      Text("4.20 ct").type_style(.FIGURE).pane(.CLEAR)
    }
  }
}

private struct LensSample: View {
  var body: some View {
    VStack(spacing: Space.GROUP) {
      Lens(LensOptics(zoom: 1.5, depth: 1)).frame(width: 180, height: 180)
      Lens(LensOptics(depth: 0.5), corner_radius: Radius.PANE).frame(height: 110)
      Lens(LensOptics(bend: -0.8)).frame(width: 240, height: 72)
    }
    .accessibilityElement()
    .accessibilityLabel("Three pieces of glass")
  }
}

@MainActor @Observable private final class Probe { var items = [Item(name: "A"), Item(name: "B"), Item(name: "C")] }
private struct Item: Identifiable { let id = UUID(); var name: String; var is_on = false }
private struct ProbeRow: View {
  @Binding var item: Item
  var body: some View { Text(item.is_on ? "on" : item.name) }
}
