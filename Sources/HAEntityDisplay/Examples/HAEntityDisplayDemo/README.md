# HAEntityDisplayDemo

A small iOS app that writes an entity the way the Home Assistant frontend would, with
HAEntityDisplay. It needs no server: the translations it uses are built in.

- **Entity**: type an entity id, a state and the attributes as JSON, or start from one of the
  fixtures (a temperature, a power sensor with a display precision, a timestamp, motion, a light,
  a cover, a thermostat, a running timer, an update, a translated select option…).
- **Reads as**: the state in words, what a tile says about it (which ticks for a timer or a
  relative time), the state's parts, and every attribute with its name and value.
- **The user's profile**: the language and the number, time and date formats, which change how
  everything above is written.

## Running it

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen)
and references the package by its path (`../..`), so changes to the package show up straight away.

```bash
cd Examples/HAEntityDisplayDemo
xcodegen generate   # only after changing project.yml
open HAEntityDisplayDemo.xcodeproj
```

Run the `HAEntityDisplayDemo` scheme on any iOS 16 or later simulator. No signing team is needed.
