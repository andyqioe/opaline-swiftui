import Opaline
import SwiftUI

/// A round lens that a person moves across the stone: with a finger, with the arrow keys, or with VoiceOver.
struct RoundLens: View {
  // The vein goes through the middle of the screen, to the top right corner.
  private static let _ON_VEIN = UnitPoint(x: 1, y: 0.55)
  private static let _ON_WIDE_VEIN = UnitPoint(x: 0.6, y: 0.35)

  let setup: LensSetup
  /// The place that a person selects in the area. The lens touches the border at 0 and at 1.
  /// Without a place, the lens is on the vein.
  @Binding var place: UnitPoint?

  @Environment(\.horizontalSizeClass) private var _width_class
  @GestureState private var _start: UnitPoint?

  var body: some View {
    GeometryReader { area in
      let range = _find_range(in: area.size)
      Lens(setup.optics)
        .frame(width: setup.size, height: setup.size)
        .gesture(_drag(range))
        .focusable()
        .onKeyPress(keys: Set(Step.allCases.map(\.key))) { press in _press_key(press.key, range) }
        .accessibilityElement()
        .accessibilityLabel("Round lens")
        .accessibilityHint("Use the actions to move the lens.")
        .accessibilityActions {
          ForEach(Step.allCases, id: \.self) { step in
            Button(step.label) { _move_lens(from: _shown_place, by: step.offset, range) }
          }
        }
        .position(
          x: setup.size / 2 + _shown_place.x * range.width, y: setup.size / 2 + _shown_place.y * range.height)
    }
  }

  private var _shown_place: UnitPoint {
    place ?? (_width_class == .regular ? Self._ON_WIDE_VEIN : Self._ON_VEIN)
  }

  private func _find_range(in area: CGSize) -> CGSize {
    CGSize(width: max(1, area.width - setup.size), height: max(1, area.height - setup.size))
  }

  private func _drag(_ range: CGSize) -> some Gesture {
    DragGesture(minimumDistance: 0, coordinateSpace: .global)
      .updating($_start) { _, start, _ in start = start ?? _shown_place }
      .onChanged { drag in _move_lens(from: _start ?? _shown_place, by: drag.translation, range) }
  }

  private func _press_key(_ key: KeyEquivalent, _ range: CGSize) -> KeyPress.Result {
    guard let step = Step.allCases.first(where: { step in step.key == key }) else { return .ignored }
    _move_lens(from: _shown_place, by: step.offset, range)
    return .handled
  }

  private func _move_lens(from start: UnitPoint, by offset: CGSize, _ range: CGSize) {
    place = UnitPoint(
      x: min(max(start.x + offset.width / range.width, 0), 1),
      y: min(max(start.y + offset.height / range.height, 0), 1))
  }
}

/// One move of the lens without a finger.
private enum Step: CaseIterable {
  case LEFT, RIGHT, UP, DOWN

  private static let _DISTANCE: CGFloat = 24

  var label: LocalizedStringKey {
    switch self {
    case .LEFT: "Move left"
    case .RIGHT: "Move right"
    case .UP: "Move up"
    case .DOWN: "Move down"
    }
  }

  var key: KeyEquivalent {
    switch self {
    case .LEFT: .leftArrow
    case .RIGHT: .rightArrow
    case .UP: .upArrow
    case .DOWN: .downArrow
    }
  }

  var offset: CGSize {
    switch self {
    case .LEFT: CGSize(width: -Self._DISTANCE, height: 0)
    case .RIGHT: CGSize(width: Self._DISTANCE, height: 0)
    case .UP: CGSize(width: 0, height: -Self._DISTANCE)
    case .DOWN: CGSize(width: 0, height: Self._DISTANCE)
    }
  }
}
