# HADashboardPanels demo

A small iOS app that opens every HADashboardPanels page outside the Home Assistant app: the calendar,
the to-do lists, the energy dashboard, history, the activity log, the map, and the updates, repairs
and discovered devices settings pages.

No server is needed. Every page reads `DashboardPanelsPreviewHost`, whose answers come from
`DashboardPanelsPreviewFixtures`: the preview home with to-do lists, a calendar, updates and a
person added, a morning of history and activity (1 June 2026, which the history and activity pages
open on), a sunny day of energy statistics for whatever period is picked, three repairs issues and
three discovered devices. What a page would change on the server is not changed, and what has no
native version yet is listed under the ellipsis button of the page's bar.

## Running it

Open `HADashboardPanelsDemo.xcodeproj` and run the `HADashboardPanelsDemo` scheme on an iOS 16.4 or
later simulator. No signing set-up is needed for the simulator; to run on a device, pick a team in
the target's Signing & Capabilities.

From the command line:

```sh
xcodebuild build -project HADashboardPanelsDemo.xcodeproj -scheme HADashboardPanelsDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Changing the project

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from
`project.yml`, which references the package by its local path (`../..`). Edit `project.yml` rather
than the project, then run `xcodegen generate` in this directory and commit both.
