import Opaline
import SwiftUI

@main
struct OpalineDemoApp: App {
  @State private var _bench = Bench()

  var body: some Scene {
    WindowGroup {
      BenchView()
        .opaline_theme()
        .environment(_bench)
        .environment(\.stone_aperture, _bench.aperture)
        .environment(\.stone_light, SIMD2(_bench.light_angle, 0))
        .preferredColorScheme(_bench.theme.color_scheme)
    }
  }
}

private struct BenchView: View {
  private enum Page { case LENS, CUTS, LIGHT, PARTS }

  @State private var _page = Page.LENS

  var body: some View {
    TabView(selection: $_page) {
      Tab("Lens", systemImage: "camera.aperture", value: Page.LENS) { LensPage(open_cuts: { _page = .CUTS }) }
      Tab("Cuts", systemImage: "diamond", value: Page.CUTS) { CutsPage() }
      Tab("Light", systemImage: "sun.max", value: Page.LIGHT) { LightPage() }
      Tab("Parts", systemImage: "magnifyingglass", value: Page.PARTS, role: .search) { PartsPage() }
    }
    .tabViewStyle(.sidebarAdaptable)
    .tabBarMinimizeBehavior(.onScrollDown)
  }
}
