# HAIconicDemo

A small iOS app that shows what HAIconic draws. It needs no server.

- **Icons**: every Material Design icon in the bundled font, with the name the font uses
  (`weather_sunny`) and the name the frontend writes (`mdi:weather-sunny`). Search with either
  spelling. Touch and hold a row to copy a name, or open it to see the icon large, at the sizes the
  app uses, and its code point.
- **Brand icons**: the logos the frontend serves under `mdi:` names that the font does not have,
  drawn from their SVG paths.
- **Size and colour**: the palette button in the toolbar of either tab sets the size (12 to 96
  points) and colour every icon is drawn at, through `IconDrawable.image(ofSize:color:)` and
  `BrandIcon.image(ofSize:color:)`.

## Running it

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen)
and references the package by its path (`../..`), so changes to the package show up straight away.

```bash
cd Examples/HAIconicDemo
xcodegen generate   # only after changing project.yml
open HAIconicDemo.xcodeproj
```

Run the `HAIconicDemo` scheme on any iOS 16.4 or later simulator. No signing team is needed.

From the command line:

```sh
xcodebuild build -project HAIconicDemo.xcodeproj -scheme HAIconicDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Changing the project

Edit `project.yml` rather than the project, then run `xcodegen generate` in this directory and
commit both.
