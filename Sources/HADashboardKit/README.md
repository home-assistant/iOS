# HADashboardKit

Reads a Home Assistant (Lovelace) dashboard configuration into a typed model. That is all it does.

- **Feature agnostic.** It knows what a dashboard configuration is, not what any part of the app
  does with one. Nothing in it is about a screen, a setting or a product feature.
- **Purpose agnostic.** It does not draw, lay out, localize, talk to a server or generate
  dashboards. The model says what the configuration says, with the frontend's defaults filled in.
  What to do with it is the reader's business: a SwiftUI renderer, a widget, a list of the
  entities a dashboard uses, a check that a dashboard can be shown.
- **A package of its own.** Foundation and [Yams](https://github.com/jpsim/Yams) (for YAML) are
  its only dependencies. No `Current`, no `L10n`, no HAKit, no SwiftUI. The compiler keeps it that
  way: the package builds alone.

## The pipeline

```
YAML text ─┐
JSON reply ─┼─▶ LovelaceValue ─▶ LovelaceParser ─▶ LovelaceDashboard ─▶ whoever reads it
generated ─┘                                        └ LovelaceView └ LovelaceSection └ LovelaceCard
```

Every source becomes a `LovelaceValue` tree first, so there is one parser whatever the dashboard
came from:

```swift
let dashboard = try LovelaceParser.dashboard(yaml: text)      // a dashboard written by hand
let dashboard = try LovelaceParser.dashboard(json: data)      // the `lovelace/config` reply
let dashboard = try LovelaceParser.dashboard(from: value)     // one built in memory
let view = LovelaceParser.view(from: value)                   // one view
let card = LovelaceParser.card(from: value)                   // one card
```

## What the parser promises

- **It never fails on what is inside a dashboard.** It only throws when the document is not a
  dashboard at all (`LovelaceParserError`).
- **It never drops what it does not know.** A card, badge or feature type with no model is kept in
  its place as `.unknown`, with its `type` and its whole configuration in `raw`. An unknown action
  or condition is `.unknown` too. `LovelaceCard.unknownTypes` and `LovelaceView.unknownCardTypes`
  list what was not read into the typed model. They say what the *parser* has no model for, never
  what a renderer can or cannot draw.
- **A missing option takes the frontend's default**, and deprecated spellings are read into the
  current ones, so a reader only looks at one: a tile's `name`, `hide_state` and `state_content`
  arrive as `primary` and `secondary`.
- **Views, sections, cards, badges and features keep their raw configuration** (`raw`), for the
  options the typed model does not carry.

One gap: the special rows of an `entities` or `glance` card (`divider`, `section`, `button`…) are
only named, in `unknownRowTypes`; their configuration is in the card's `raw`.

## What is modelled

`Sources/Model` mirrors the frontend's configuration types, named after them
(`LovelaceTileCard` is `TileCardConfig`).

Cards: `heading`, `tile`, `area`, `home-summary`, `shortcut`, `repairs`, `updates`,
`discovered-devices`, `markdown`, `empty-state`, `conditional`, `picture-entity`, `media-control`,
`entities`, `vertical-stack`, `horizontal-stack`, `grid`, `button`, `entity`, `glance`, `gauge`,
`light`, `thermostat`, `sensor`, `weather-forecast`, `clock`, `picture`, `toggle-group`, `alert`,
`logbook`, `starting` and `recovery-mode`. Badges: `entity`, `shortcut`, `alert`. Also views
(sections, panel, masonry, sidebar), their headers, actions, visibility conditions, card features
and grid options.

To add a card type:

1. Add its configuration struct under `Sources/Model/Cards`, with an `init(value:)`.
2. Add a case to `LovelaceCardContent` and map its `type` there.

That is the whole change here. Its size in a grid, how it is drawn and what words it shows belong
to whoever renders it.

## What is not here

| Concern | Where it lives |
|---------|----------------|
| Generating the built-in dashboards (the frontend's strategies) and the registries they read | `Sources/HADashboardStrategies` |
| How big a card is in a grid when its configuration does not say | the renderer (`Sources/App/Frontend/NativeHome/Dashboard/Layout`) |
| Drawing, colours, icons, words | the renderer |
| Reading a dashboard from a server | the app |

Visibility conditions are the one piece of behaviour kept beside the model
(`LovelaceCondition.isMet(in:)`). It answers whether a condition holds for facts the caller hands
it in a `LovelaceConditionContext`; it reads no state of its own and decides nothing about what a
hidden card becomes.

## Building

```bash
cd Sources/HADashboardKit
swift build
```
