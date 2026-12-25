# Opaline for SwiftUI

Glass components for SwiftUI, over an opal that Metal draws.

| Light opal | Black opal | Tune the lens |
| --- | --- | --- |
| ![A round lens bends the fire of a light opal](docs/images/lens_light.jpg) | ![A round lens on a black opal](docs/images/lens_dark.jpg) | ![A sheet of glass with six sliders for the lens](docs/images/tune_light.jpg) |

- **The stone.** Metal draws a blue opal. Bragg’s law gives each crystal plate its color, so the fire changes when you tilt the phone.
- **The lens.** `Lens` is a piece of glass that Metal draws on the opal. You set its zoom, bend, depth, dispersion and frost.
- **The controls.** They are the controls of SwiftUI, with the colors and the type of Opaline. iOS makes them of Liquid Glass.
- **No work at rest.** The GPU draws only when something changes.

This is the SwiftUI version of [Opaline for React](https://github.com/andyqioe/opaline). Both versions draw the same stone.

## Install

Add the package in Xcode, or add this line to `Package.swift`:

```swift
.package(url: "https://github.com/andyqioe/opaline-swiftui", branch: "main")
```

You need iOS 26 or iPadOS 26, and Xcode 26 or later.

## Use

Put `opaline_theme()` at the root of the app. Put `stone_background()` on each screen.

```swift
import Opaline
import SwiftUI

struct CutScreen: View {
  var body: some View {
    VStack(spacing: Space.PANE) {
      Lens().frame(width: 220, height: 220)
      VStack(alignment: .leading, spacing: Space.FIELD) {
        Text("Blue ridge 7").type_style(.HEADING)
        Button("Save the cut") {}.buttonStyle(.borderedProminent)
      }
      .pane()
    }
    .stone_background()
    .opaline_theme()
  }
}
```

The fire follows the tilt of the device. If a person sets Reduce Motion, it does not move.

## Screens

The demo app has four pages. On an iPad, the tab bar can become a sidebar.

| Cutting list | Form | Alert |
| --- | --- | --- |
| ![A list of opal cuts on a pane of glass](docs/images/cuts_light.jpg) | ![A form that shows an error](docs/images/form_light.jpg) | ![An alert, with the opal out of focus](docs/images/alert_dark.jpg) |

| Light and focus | Parts | Search |
| --- | --- | --- |
| ![Two sliders that change the light](docs/images/light_dark.jpg) | ![The list of parts](docs/images/parts_light.jpg) | ![A search in the list of parts](docs/images/search_light.jpg) |

## The lens

The frame of a `Lens` gives its size. The corner radius gives its shape. Without a corner radius, the lens is a circle or a capsule.

```swift
Lens(LensOptics(zoom: 1.6, bend: 1.4, depth: 1), corner_radius: 40)
```

| Property | Function | Default value |
| --- | --- | --- |
| `zoom` | How much larger the opal is behind the middle of the glass. | 1.25 |
| `bend` | How far the rim bends the light. A value below 0 bends it in the other direction. | 1.1 |
| `depth` | Width of the curved rim, from 0 to 1. At 1, the glass is a dome. | 0.6 |
| `dispersion` | How much the rim separates the colors. | 2.2 |
| `frost` | Blur of the opal behind the glass, in points. | 0 |

## Components

SwiftUI has most of the components. Opaline adds only the components that SwiftUI does not have on iOS.

| Opaline for React | Opaline for SwiftUI |
| --- | --- |
| Stone | **`stone_background()`** |
| Glass, List | **`Lens`**, **`pane()`** |
| Field, Input | **`Field`** with a `TextField` |
| Combobox | **`Combobox`** |
| Checkbox | `Toggle` with **`CheckboxStyle`** |
| Badge | **`Badge`** |
| Toast | **`toast()`** |
| Button | `Button` with `.borderedProminent`, `.bordered` or `.glass` |
| Dialog, Sheet, Modal | `alert()`, `sheet()` |
| Menu, ContextMenu, Select | `Menu`, `contextMenu()`, `Picker` |
| SegmentedControl, RadioGroup | `Picker` with `.segmented` or `.inline` |
| Switch, Slider, Stepper | `Toggle`, `Slider`, `Stepper` |
| Progress, Spinner | `ProgressView` |
| TabBar, Sidebar, Toolbar | `TabView`, `toolbar()` |
| SearchField | `searchable()` |
| Icon | `Image(systemName:)` |
| ScrollArea | `ScrollView` |

The names in bold are in this package. `Palette`, `TypeStyle`, `Space` and `Radius` have the colors, the text styles, the distances and the corner radii.

## How a frame starts

1. Each `Lens` tells the background its place, with an anchor preference.
2. `stone_background()` makes a `StoneScene` from the theme, the light, the focus and the places.
3. `StoneView` compares the scene with the last scene. It asks for a new image only when they are different.
4. `StoneRenderer` draws the image with Metal.
5. iOS bends this image in each control of Liquid Glass.

The renderer has three passes:

| Pass | Runs when | Function |
| --- | --- | --- |
| `carve` | The view has a new size | Makes layers of crystal plates. Each plate has a tilt and a sphere diameter. |
| `light` | The light or the theme changes | Bragg’s law gives each plate its color. |
| `lens` | One of the values changes | Shows the stone through a macro lens, and draws the glass of each `Lens`. |

## Change the code

Open `Demo/OpalineDemo.xcodeproj` in Xcode and run the app.

| Path | Function |
| --- | --- |
| `Sources/Opaline/Shaders/` | The Metal code of the stone and the lens. |
| `Sources/Opaline/Stone/` | The renderer, the background and the tilt of the device. |
| `Sources/Opaline/Lens/` | The lens and its properties. |
| `Sources/Opaline/Parts/` | The components that SwiftUI does not have. |
| `Sources/Opaline/Theme/` | Colors, type and distances. |
| `Demo/` | The demo app and its UI tests. |
| `Tests/` | The tests of the library. |

### Tests

```sh
DEVICE='platform=iOS Simulator,name=iPhone 17 Pro'
xcodebuild test -scheme Opaline -destination "$DEVICE"
xcodebuild test -project Demo/OpalineDemo.xcodeproj -scheme OpalineDemo -destination "$DEVICE"
```

| File | Function |
| --- | --- |
| `StoneTests` | Draws the stone with Metal and reads the pixels: both opals, the focus, the light and a lens. It also makes sure that a stone at rest uses no GPU time. |
| `SpectrumTests`, `ThemeTests` | The color of each wavelength, the font, and the contrast of the text. |
| `BenchTests` | Uses the demo app as a person does. |
| `AccessTests` | Runs the accessibility audit of Xcode on each page. |
| `ScreenshotTests` | Takes the pictures of this file. Set `TEST_RUNNER_SHOTS_DIR` to a folder. |

The tests run in the simulator. Not tested: a real iPhone, and VoiceOver.

### Decisions

| Decision | Reason |
| --- | --- |
| The controls use Apple’s Liquid Glass | Opaline for React uses Glisse, a copy of Liquid Glass for the web. On iOS, the original is available. It works with VoiceOver, Dynamic Type and Reduce Transparency. |
| Metal draws the opal and the `Lens` | Liquid Glass has no property for its zoom, its bend or its colors. |
| One pass draws the stone and all lenses | A lens must read the pixels of the stone. In one pass, it reads the texture directly. |
| iOS 26 or later | This is the first version with Liquid Glass. |
| SF Symbols for the icons | Each iPhone has them, and they follow the size and the weight of the text. |
| Geologica for the content, the system font in bars | The titles look the same as in the React version. The bars look the same as in each other app. |
| Text on glass has a contrast of 4.5:1 or more | A person must be able to read all text. |
| Names in snake_case | Only the names of Apple keep their style. |

## Credits

The design of the glass in the React version comes from [Glisse](https://github.com/0kzh/glisse) by Kelvin Zhang. The typeface Geologica has the [SIL Open Font License](Sources/Opaline/Fonts/OFL.txt).
