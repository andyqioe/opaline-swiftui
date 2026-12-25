import Opaline
import SwiftUI

/// How the GPU makes the opal, with controls for the lens and the light.
struct LightPage: View {
  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(spacing: Space.PANE) {
          StepsPane()
          OpticsPane()
          FirePane()
          Text("Code draws the opal. It is not a photo. The typeface is Geologica, with the SIL Open Font License.")
            .type_style(.NOTE)
            .frame(maxWidth: .infinity, alignment: .leading)
            .pane()
        }
        .frame(maxWidth: 560)
        .padding(Space.FIELD)
      }
      .stone_background()
      .toolbar { ThemeMenu() }
    }
  }
}

private struct StepsPane: View {
  private struct Step: Identifiable {
    let id: LocalizedStringKey
    let icon: String
    let text: LocalizedStringKey
  }

  private static let _STEPS = [
    Step(
      id: "Carve", icon: "square.3.layers.3d",
      text: "Metal makes layers of crystal plates. Each plate has a tilt and a sphere diameter. It does this one time for each screen size."),
    Step(
      id: "Light", icon: "sun.max",
      text: "Bragg’s law gives each plate its color. Spheres of 195 nm shine violet-blue, and spheres of 262 nm shine red."),
    Step(
      id: "Lens", icon: "camera.aperture",
      text: "A macro lens has a thin plane of focus. The vein stays sharp, and the blue field goes soft."),
    Step(
      id: "Glass", icon: "circle.dotted.circle",
      text: "Each lens bends blue light more than red light, so its rim shows a spectrum. Liquid Glass bends the image again."),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: Space.PANE) {
      Text("How the light goes through").type_style(.TITLE).accessibilityAddTraits(.isHeader)
      ForEach(Self._STEPS) { step in
        VStack(alignment: .leading, spacing: Space.ICON) {
          Label(step.id, systemImage: step.icon).type_style(.HEADING)
          Text(step.text)
        }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .pane()
  }
}

private struct OpticsPane: View {
  @Environment(Bench.self) private var _bench

  var body: some View {
    @Bindable var bench = _bench
    let aperture = "f/" + bench.aperture.formatted(.number.precision(.fractionLength(1)))
    let angle = Int((bench.light_angle * 20).rounded())
    VStack(alignment: .leading, spacing: Space.PANE) {
      LabeledSlider(label: "Aperture", text: aperture, value: $bench.aperture, range: 1.4...16)
      LabeledSlider(label: "Angle of the light", text: "\(angle)°", value: $bench.light_angle, range: -1...1)
      Text("At f/16, all of the opal is sharp. The tilt of the phone also moves the light.")
        .type_style(.NOTE)
        .foregroundStyle(Palette.INK_SOFT)
    }
    .pane()
  }
}

private struct FirePane: View {
  private struct Fire: Identifiable {
    let id: Int  // Sphere diameter in nm.
    let color: Color
  }

  private static let _FIRES = [
    Fire(id: 195, color: Palette.FIRE_VIOLET),
    Fire(id: 210, color: Palette.FIRE_CYAN),
    Fire(id: 224, color: Palette.FIRE_GREEN),
    Fire(id: 241, color: Palette.FIRE_YELLOW),
    Fire(id: 247, color: Palette.FIRE_ORANGE),
    Fire(id: 262, color: Palette.FIRE_CORAL),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: Space.FIELD) {
      Text("The fire of each sphere, in nm").type_style(.LABEL)
      HStack(spacing: Space.LABEL) {
        ForEach(Self._FIRES) { fire in
          VStack(spacing: Space.ICON) {
            Capsule().fill(fire.color).frame(height: 44)
            Text(fire.id, format: .number).type_style(.NOTE)
          }
          .accessibilityElement(children: .combine)
        }
      }
    }
    .pane()
  }
}
