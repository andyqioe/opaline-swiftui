# Opaline for SwiftUI

Glass components for SwiftUI, over an opal that Metal draws.

| Light opal | Black opal | Tune the lens |
| --- | --- | --- |
| ![A round lens bends the fire of a light opal](docs/images/lens_light.jpg) | ![A round lens on a black opal](docs/images/lens_black.jpg) | ![A sheet of glass with six sliders for the lens](docs/images/tune_light.jpg) |

- **The stone.** Metal draws a blue opal. Bragg’s law gives each crystal plate its color, so the fire changes when you tilt the phone.
- **The lens.** `Lens` is a piece of glass that Metal draws on the opal. You set its zoom, bend, depth, dispersion and frost.
- **The controls.** They are the controls of SwiftUI, with the colors and the type of Opaline. iOS makes them of Liquid Glass.
- **No work at rest.** The GPU draws only when something changes.

This is the SwiftUI version of [Opaline for React](https://github.com/andyqioe/opaline). Both versions draw the same stone.

## Install

You need iOS 26 or iPadOS 26, and Xcode 26 or later.

1. Add the package in Xcode, or add this line to `Package.swift`:

   ```swift
   .package(url: "https://github.com/andyqioe/opaline-swiftui", branch: "main")
   ```

2. Open `AccentColor` in the asset catalog of your app. Set the color to `#4A35D9`, and set the dark color to `#6C5CFA`. SwiftUI uses it for filled buttons, sliders and selected tabs.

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

The [brand guide](https://github.com/andyqioe/opaline/blob/main/docs/README.md) of the React version has the rules for color, type, space, motion and voice.

## Screens

The demo app has four pages.

| Cutting list | Form | Alert |
| --- | --- | --- |
| ![A list of opal cuts on a pane of glass](docs/images/cuts_light.jpg) | ![A form on a sheet of glass](docs/images/form_light.jpg) | ![An alert, with the opal out of focus](docs/images/alert_black.jpg) |

| Light and focus | Parts | Search |
| --- | --- | --- |
| ![Two sliders that change the light](docs/images/light_black.jpg) | ![The list of parts](docs/images/parts_light.jpg) | ![A search in the list of parts](docs/images/search_light.jpg) |

On an iPad, the tabs are in a sidebar.

![The demo app on an iPad, with a round lens on the vein of the opal](docs/images/wide_lens.jpg)

## Components

| | | |
| --- | --- | --- |
| ![Buttons](docs/images/part_button.jpg) Button | ![A menu](docs/images/part_menu.jpg) Menu | ![An alert](docs/images/part_alert.jpg) Alert |
| ![Switches](docs/images/part_switch.jpg) Switch | ![Checkboxes](docs/images/part_checkbox.jpg) Checkbox | ![A radio group](docs/images/part_radio_group.jpg) Radio group |
| ![A picker with three segments](docs/images/part_segments.jpg) Segments | ![A slider](docs/images/part_slider.jpg) Slider | ![A stepper](docs/images/part_stepper.jpg) Stepper |
| ![Two fields, one with an error](docs/images/part_field.jpg) Field | ![A combobox](docs/images/part_combobox.jpg) Combobox | ![Three badges](docs/images/part_badge.jpg) Badge |
| ![A progress bar and a spinner](docs/images/part_progress.jpg) Progress | ![A toast with an undo button](docs/images/part_toast.jpg) Toast | ![Two panes of glass](docs/images/part_pane.jpg) Pane |

SwiftUI has most of the components. Opaline adds only the components that SwiftUI does not have on iOS. This package has the names in bold.

| Opaline for React | Opaline for SwiftUI |
| --- | --- |
| Stone | **`stone_background()`** |
| Glass, List | **`Lens`**, **`pane()`** |
| Field, Input | **`Field`** with a `TextField` |
| Combobox | **`Combobox`** |
| Checkbox | `Toggle` with **`CheckboxStyle`** |
| RadioGroup | **`RadioGroup`** |
| Badge | **`Badge`** |
| Toast | **`toast()`** |
| Button | `Button` with `.borderedProminent`, `.bordered` or `.glass` |
| Dialog, Sheet, Modal | `alert()`, `sheet()` with **`sheet_title()`** |
| Menu, ContextMenu, Select | `Menu`, `contextMenu()`, `Picker` |
| SegmentedControl | `Picker` with `.segmented` |
| Switch, Slider, Stepper | `Toggle`, `Slider`, `Stepper` |
| Progress, Spinner | `ProgressView` |
| TabBar, Sidebar, Toolbar | `TabView`, `toolbar()` |
| SearchField | `searchable()` |
| Icon | `Image(systemName:)` |
| ScrollArea | `ScrollView` |

`Palette`, `TypeStyle`, `Space` and `Radius` have the colors, the text styles, the distances and the corner radii.

### The lens

<img src="docs/images/part_lens.jpg" width="402" alt="Three pieces of glass: a circle, a rectangle and a capsule">

The frame of a `Lens` gives its size. The corner radius gives its shape. Without a corner radius, the lens is a circle or a capsule.

```swift
Lens(LensOptics(zoom: 1.5, depth: 1)).frame(width: 180, height: 180)
Lens(LensOptics(depth: 0.5), corner_radius: Radius.PANE).frame(height: 110)
Lens(LensOptics(bend: -0.8)).frame(width: 240, height: 72)
```

| Property | Function | Default value |
| --- | --- | --- |
| `zoom` | How much larger the opal is behind the middle of the glass. | 1.25 |
| `bend` | How far the rim bends the light. A value below 0 bends it in the other direction. | 1.1 |
| `depth` | Width of the curved rim, from 0 to 1. At 1, the glass is a dome. | 0.6 |
| `dispersion` | How much the rim separates the colors. | 2.2 |
| `frost` | Blur of the opal behind the glass, in points. | 0 |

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

Open `Demo/OpalineDemo.xcodeproj` in Xcode and run the app in a simulator. To run it on a device, first select your team in the signing settings.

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
| Metal draws the opal and the `Lens` | Liquid Glass has no property for its zoom, its bend or its dispersion. |
| One pass draws the stone and all lenses | A lens must read the pixels of the stone. In one pass, it reads the texture directly. |
| iOS 26 or later | This is the first version with Liquid Glass. |
| The accent color is in the app, not in the package | iOS reads it only from the app. Then one value sets the color of all controls. |
| Only filled buttons, marks, tracks and the selected tab have the accent color | Purple text on dark glass is difficult to read. The other buttons have the color of the text. |
| SF Symbols for the icons | Each iPhone has them, and they follow the size and the weight of the text. |
| Geologica for the content, the system font in bars, segments and alerts | SwiftUI has no property for the font of these controls. |
| Text on glass has a contrast of 4.5:1 or more | A person must be able to read all text. |
| A class with `@Observable` for each cut of the demo | When you remove an element of an array, a `Toggle` with a binding to this element stops the app. This is a fault of SwiftUI: it also occurs with the standard switch. |
| Names in snake_case | Only the names of Apple keep their style. |

## Licenses

Opaline has the [MIT license](LICENSE). It contains work of other people, with these licenses:

- [PCG3D](https://github.com/markjarzynski/PCG3D): MIT, Copyright 2020 Mark Jarzynski and Marc Olano. The noise in the stone uses this hash function. The notice is in [`noise.h`](Sources/Opaline/Shaders/noise.h).
- Geologica: [SIL Open Font License](Sources/Opaline/Fonts/OFL.txt), Copyright 2020 The Geologisk Project Authors.

The design of the glass in the React version comes from [Glisse](https://github.com/0kzh/glisse) by Kelvin Zhang.
