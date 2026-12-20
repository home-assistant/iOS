# HADashboardPanels

The pages a Home Assistant server offers beside its dashboards, drawn natively in SwiftUI: the calendar, the
to-do lists, the energy dashboard, history, the logbook (activity), the map, the media browser, the user's
profile, and the settings pages for updates, repairs and discovered devices.

It knows nothing of the app that shows it. A host conforms to `DashboardPanelsHost`: it hands over the
`DashboardContext` (states, the server's answers, actions), what the pages read beyond it (history, logbook,
energy statistics, repairs, discovery flows), where to keep a page's choices, its own surroundings (theme,
environment), presentations and view picker. The pages say their words through `DashboardPanelStrings`,
English unless the host sets its translations in `\.dashboardPanelStrings`, and each page takes the bar
items the host wants beside its own.

`DashboardPanelsPreviewHost` is a host with fixture data and no server, for previews, tests and the demo.

## Tests

```sh
xcodebuild test -scheme HADashboardPanels -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.0'
```

The snapshot tests draw each page on the preview host, light and dark, and the energy cards over a fixed day.
Their references were recorded on an iPhone 17 simulator running iOS 27.0, the one the iOS app's CI pins. To
record them again, set `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all` in the environment of the `xcodebuild` call.

## Demo

`Examples/HADashboardPanelsDemo` lists every page and opens it on the preview host. Open
`HADashboardPanelsDemo.xcodeproj` (or `xcodegen generate` from its `project.yml`) and run it in a simulator.
