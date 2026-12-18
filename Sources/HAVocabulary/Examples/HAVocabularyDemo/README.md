# HAVocabularyDemo

A small iOS app that shows what HAVocabulary knows, from built-in fixtures. It needs no server.

- **Domains**: type an entity id and see its domain, or browse every domain and the feature flags
  of the ones that have them.
- **Actions, device classes, states**: every case with the raw value the server uses, searchable.
- **Feature flags**: pick a kind of entity, type a `supported_features` number or switch its bits
  on and off, and see which features the package says it has.
- **A thermostat**: a climate entity read with `ClimateControlState`, with a target temperature
  that stays inside the entity's range.

## Running it

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen)
and references the package by its path (`../..`), so changes to the package show up straight away.

```bash
cd Examples/HAVocabularyDemo
xcodegen generate   # only after changing project.yml
open HAVocabularyDemo.xcodeproj
```

Run the `HAVocabularyDemo` scheme on any iOS 16 or later simulator. No signing team is needed.
