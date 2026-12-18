# HAVocabulary

The words Home Assistant uses for its entities, as the server and the frontend spell them:

- `Domain` (`light`, `input_select`…), read from an entity id with `Domain(entityId:)`, and `Domain.State`;
- `Service`, the actions a card or a control performs (`turn_on`, `select_option`…);
- `DeviceClass`;
- the feature flags each kind of entity reports in `supported_features` (`FanFeature`, `MediaPlayerFeature`,
  `VacuumFeature`, `ClimateEntityFeature`…), each with `isSupported(by:)`;
- a thermostat's modes and its controls' state (`ClimateHvacMode`, `ClimateControlState`).

Foundation only, so anything that talks about entities can depend on it without a database or a UI framework.
Built in the Home Assistant iOS app (`Sources/HAVocabulary` in home-assistant/iOS) and published to
github.com/bgoncal/HAVocabulary.

## Tests

```sh
swift test
```

The snapshot tests write tables of every domain, action, device class and flag to `Tests/__Snapshots__`. To
record them again after a deliberate change, run with `SNAPSHOT_TESTING_RECORD=all`.

## Demo

`Examples/HAVocabularyDemo` is an app to browse the vocabulary: type an entity id to see its domain, turn a
`supported_features` number into flags and back. Open `HAVocabularyDemo.xcodeproj` (or `xcodegen generate` from
its `project.yml`) and run it in a simulator.
