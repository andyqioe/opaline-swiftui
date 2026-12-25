import SwiftUI

/// A part of the design system that the demo shows on its own screen.
enum Part: CaseIterable, Identifiable {
  case BUTTON, MENU, SWITCH, CHECKBOX, SEGMENTS, RADIO_GROUP, SLIDER, STEPPER
  case FIELD, COMBOBOX, BADGE, PROGRESS, TOAST, ALERT, PANE, LENS

  enum Group: String, CaseIterable, Identifiable {
    case ACTIONS = "Actions"
    case SELECTION = "Selection"
    case VALUES = "Values and text"
    case STATUS = "Status"
    case GLASS = "Glass"

    var id: Self { self }
  }

  struct Facts {
    let title: String
    let group: Group
    let icon: String
    let note: LocalizedStringKey  // When to use the part.
  }

  var id: Self { self }

  var facts: Facts {
    switch self {
    case .BUTTON:
      Facts(
        title: "Button", group: .ACTIONS, icon: "button.horizontal",
        note: "Starts an action. Use one filled button for each screen.")
    case .MENU:
      Facts(
        title: "Menu", group: .ACTIONS, icon: "ellipsis.circle",
        note: "Shows more actions. Touch and hold the pane to open the same menu.")
    case .ALERT:
      Facts(
        title: "Alert", group: .ACTIONS, icon: "exclamationmark.bubble",
        note: "Asks one question. The opal goes out of focus.")
    case .SWITCH:
      Facts(
        title: "Switch", group: .SELECTION, icon: "switch.2",
        note: "Sets one thing on or off, with an immediate effect.")
    case .CHECKBOX:
      Facts(
        title: "Checkbox", group: .SELECTION, icon: "checkmark.square",
        note: "Selects things in a form or a list.")
    case .SEGMENTS:
      Facts(
        title: "Segments", group: .SELECTION, icon: "square.split.2x1",
        note: "Selects one of two to five values.")
    case .RADIO_GROUP:
      Facts(
        title: "Radio group", group: .SELECTION, icon: "list.bullet",
        note: "Selects one value from a short list.")
    case .SLIDER:
      Facts(
        title: "Slider", group: .VALUES, icon: "slider.horizontal.3",
        note: "Sets a value in a range.")
    case .STEPPER:
      Facts(
        title: "Stepper", group: .VALUES, icon: "plus.forwardslash.minus",
        note: "Changes a value in small steps.")
    case .FIELD:
      Facts(
        title: "Field", group: .VALUES, icon: "character.cursor.ibeam",
        note: "Has a label, a control and one line of help. An error tells how to correct the value.")
    case .COMBOBOX:
      Facts(
        title: "Combobox", group: .VALUES, icon: "chevron.up.chevron.down",
        note: "Accepts a value from a menu, or a new value.")
    case .BADGE:
      Facts(
        title: "Badge", group: .STATUS, icon: "seal",
        note: "Shows a state in one or two words, with an icon.")
    case .PROGRESS:
      Facts(
        title: "Progress", group: .STATUS, icon: "progress.indicator",
        note: "Shows how much of a task is complete.")
    case .TOAST:
      Facts(
        title: "Toast", group: .STATUS, icon: "text.bubble",
        note: "Confirms an action, and can undo it. It goes away after 8 seconds.")
    case .PANE:
      Facts(
        title: "Pane", group: .GLASS, icon: "rectangle.roundedtop",
        note: "Holds text, a list or a form. Do not put a pane on a pane.")
    case .LENS:
      Facts(
        title: "Lens", group: .GLASS, icon: "circle.dotted.circle",
        note: "Metal draws this glass. Its frame and its corner radius give the shape.")
    }
  }
}
