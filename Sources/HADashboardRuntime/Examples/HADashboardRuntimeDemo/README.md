# HADashboardRuntime demo

A small iOS app that shows what HADashboardRuntime works out of a server's answers, outside the Home
Assistant app. The runtime draws nothing, so the app shows its output as it is:

- **Server**: one of three sets of answers kept in the app (`DemoServer`): a family house on two
  floors, a one-room flat, and the family house while Home Assistant is still starting. Each is the
  config, user, registries, panels and frontend settings a server would send, read into
  `DashboardServerData`, and its entities' states.
- **Home dashboard** and **Summary panels**: each view `DashboardGenerator` generates, as the JSON
  configuration a renderer is handed. The share button exports it.
- **Entities**: what the entity rules (`DashboardEntityPresenter`) say of each entity: its name and
  where it is, its state in words, whether it counts as on, and the theme variable its colour is
  looked up in first.

No server is needed.

## Running it

Open `HADashboardRuntimeDemo.xcodeproj` and run the `HADashboardRuntimeDemo` scheme on an iOS 16.4
or later simulator. No signing set-up is needed for the simulator; to run on a device, pick a team
in the target's Signing & Capabilities.

From the command line:

```sh
xcodebuild build -project HADashboardRuntimeDemo.xcodeproj -scheme HADashboardRuntimeDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Changing the project

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from
`project.yml`, which references the package by its local path (`../..`). Edit `project.yml` rather
than the project, then run `xcodegen generate` in this directory and commit both.
