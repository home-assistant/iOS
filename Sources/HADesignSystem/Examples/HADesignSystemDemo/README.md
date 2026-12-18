# HADesignSystem demo

A small iOS app that shows every HADesignSystem component outside the Home Assistant app. It opens
`ComponentsLibraryView` from the `HADesignSystemGallery` product: each category lists its components
with all their variants, and the Widgets entry draws the widgets at the sizes the system gives them.

The palette button in the toolbar switches between:

- **Appearance**: System, Light or Dark.
- **Theme**: the frontend's default colours, or one of two example themes (Ocean, Sunset). Each is an
  `HAThemePalette` built in `DemoTheme.swift`, mapping the frontend's colour variables to light and
  dark colours the way a Home Assistant theme does.

## Running it

Open `HADesignSystemDemo.xcodeproj` and run the `HADesignSystemDemo` scheme on an iOS 16 or later
simulator. No signing set-up is needed for the simulator; to run on a device, pick a team in the
target's Signing & Capabilities.

From the command line:

```sh
xcodebuild build -project HADesignSystemDemo.xcodeproj -scheme HADesignSystemDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Changing the project

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from
`project.yml`, which references the package by its local path (`../..`). Edit `project.yml` rather
than the project, then run `xcodegen generate` in this directory and commit both.
