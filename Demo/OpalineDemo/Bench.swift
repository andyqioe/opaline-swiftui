import Observation
import Opaline
import SwiftUI

/// The state that the pages of the demo share.
@MainActor
@Observable
final class Bench {
  static let REST_APERTURE = 2.8

  var theme = Theme.SYSTEM
  var aperture = Bench.REST_APERTURE
  var light_angle = 0.0
  var lens = LensSetup()
  var cuts = Cut.make_samples()
}

struct LensSetup: Equatable {
  var size = 220.0
  var optics = LensOptics()
}

enum Theme: CaseIterable, Identifiable {
  case SYSTEM, LIGHT, BLACK

  var id: Self { self }

  var label: LocalizedStringKey {
    switch self {
    case .SYSTEM: "Same as the system"
    case .LIGHT: "Light opal"
    case .BLACK: "Black opal"
    }
  }

  var color_scheme: ColorScheme? {
    switch self {
    case .SYSTEM: nil
    case .LIGHT: .light
    case .BLACK: .dark
    }
  }
}

/// The button in the toolbar that changes the opal.
struct ThemeMenu: View {
  @Environment(Bench.self) private var _bench

  var body: some View {
    @Bindable var bench = _bench
    Menu("Opal", systemImage: "circle.lefthalf.filled") {
      Picker("Opal", selection: $bench.theme) {
        ForEach(Theme.allCases) { theme in Text(theme.label) }
      }
    }
  }
}
