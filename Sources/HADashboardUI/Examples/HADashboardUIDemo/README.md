# HADashboardUI demo

A small iOS app that shows the HADashboardUI renderer outside the Home Assistant app. It draws the
preview home of `DashboardPreviewFixtures` (a few rooms on two floors, with lights, a thermostat,
blinds, a fan, a lock, an alarm, a speaker and some sensors) as the home dashboard the app would
generate for it.

- **Dashboard views**: the overview, each area and the other views of the generated dashboard, each
  drawn with `DashboardViewScreen`. A card that goes to another view pushes it.
- **Entity details**: every entity of the preview home, each opening its `DashboardMoreInfoView`, as
  tapping its card does.

No server is needed. What a card asks for that would need one (toggling a light, calling an action,
opening a page of the frontend) is said in an alert rather than done.

## Running it

Open `HADashboardUIDemo.xcodeproj` and run the `HADashboardUIDemo` scheme on an iOS 16.4 or later
simulator. No signing set-up is needed for the simulator; to run on a device, pick a team in the
target's Signing & Capabilities.

From the command line:

```sh
xcodebuild build -project HADashboardUIDemo.xcodeproj -scheme HADashboardUIDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Changing the project

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from
`project.yml`, which references the package by its local path (`../..`). Edit `project.yml` rather
than the project, then run `xcodegen generate` in this directory and commit both.
