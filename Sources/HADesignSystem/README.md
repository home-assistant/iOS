# HADesignSystem

The Home Assistant frontend's components, ported to SwiftUI: buttons, cards, tiles, controls (sliders,
switches, selects), the more-info dialogs' parts, charts, the energy cards, and the colours and themes they are
drawn in. Each component names the frontend element it is the counterpart of (`FrontendComponent`), and a test
keeps that mapping complete.

- `HADesignSystem`: the components.
- `HADesignSystemGallery`: every component with its variants (`DesignSystemComponent`, `ComponentsLibraryView`),
  to browse and to snapshot. Not part of the library.

iOS 16 and watchOS 9 (the watch takes the parts that draw there). Depends on HAIconic and SFSafeSymbols. Built
in the Home Assistant iOS app (`Sources/HADesignSystem` in home-assistant/iOS) and published to
github.com/bgoncal/HADesignSystem.

## Host settings

`HADesignSystemEnvironment.current` takes the host's words, its haptics and its report-an-issue address.
`HAThemeStore.current` is the theme palette colours resolve through; `nil` draws the frontend's defaults.

## Tests

```sh
xcodebuild test -scheme HADesignSystem-Package -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.0'
```

The gallery snapshot tests draw every component, light and dark. Their references were recorded on an iPhone 17
simulator running iOS 27.0, the one the iOS app's CI pins; other devices and OS versions draw text slightly
differently. To record them again, set `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all` in the environment of the
`xcodebuild` call.

## Demo

`Examples/HADesignSystemDemo` opens the gallery, with a menu for light or dark and a few themes. Open
`HADesignSystemDemo.xcodeproj` (or `xcodegen generate` from its `project.yml`) and run it in a simulator.
