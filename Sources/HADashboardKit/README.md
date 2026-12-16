# HADashboardKit

Reads a Home Assistant (Lovelace) dashboard configuration into a typed model the app can draw with
native views, and generates the built-in home dashboard the way the web frontend does.

It has no UI and knows nothing about the app: no `Current`, no `L10n`, no HAKit. Its only dependency
is [Yams](https://github.com/jpsim/Yams), for YAML.

## The pipeline

```
YAML text ─┐
JSON reply ─┼─▶ LovelaceValue ─▶ LovelaceParser ─▶ LovelaceDashboard ─▶ native views (in the app)
strategy  ─┘                                        └ LovelaceView └ LovelaceSection └ LovelaceCard
```

Every source becomes a `LovelaceValue` tree first, so there is one parser whatever the dashboard
came from:

```swift
let dashboard = try LovelaceParser.dashboard(yaml: text)          // a dashboard written by hand
let dashboard = try LovelaceParser.dashboard(json: data)          // the `lovelace/config` reply
let dashboard = LovelaceStrategyResolver(hass: snapshot).homeDashboard()   // the built-in one
```

The parser never fails on what is inside a dashboard. A card type it has no model for (a custom
card included) is kept as `.unsupported` with its raw configuration, an unknown action or condition
is kept as `.unknown`, and a missing option takes the frontend's default. It only throws when the
document is not a dashboard at all.

## What is modelled

`Sources/Model` mirrors the frontend's configuration types, named after them
(`LovelaceTileCard` is `TileCardConfig`). Deprecated spellings are read into the current ones, so a
renderer only looks at one: a tile's `name`, `hide_state` and `state_content` arrive as `primary`
and `secondary`.

The cards with a model are the ones the home dashboard is made of (`heading`, `tile`, `area`,
`home-summary`, `shortcut`, `repairs`, `updates`, `discovered-devices`, `markdown`, `empty-state`,
`conditional`, `picture-entity`, `media-control`, `entities`, the three stacks, `starting` and
`recovery-mode`) and the most common ones of a dashboard written by hand: `button`, `entity`,
`glance`, `gauge`, `light`, `thermostat`, `sensor`, `weather-forecast`, `clock`, `picture`,
`toggle-group`, `alert` and `logbook`. To add one:

1. Add its configuration struct under `Sources/Model/Cards`, with an `init(value:)`.
2. Add a case to `LovelaceCardContent` and map its `type` there.
3. Give it its default size in `Layout/LovelaceCard+GridSize.swift`, from the frontend card's
   `getGridOptions`.
4. Draw it in the app (`Sources/App/Frontend/NativeHome/Dashboard`).

A renderer that would rather leave a view to the web frontend than draw it with a hole in it asks
`LovelaceView.unsupportedCardTypes`. It names every card type with no model, and every part of a
modelled card that has none (`tile:climate-hvac-modes`, `entities:divider`, `clock:analog`). The
app draws every view natively and puts a placeholder where a card type has no model; the list is
there for a renderer that would rather decide view by view.

Visibility conditions are evaluated here too (`LovelaceCondition.isMet(in:)`), against a
`LovelaceConditionContext` the app fills with live states.

## Strategies

A generated dashboard has no configuration on the server: the frontend builds it in the browser
from the registries. `Sources/Strategy` is a port of that code, kept close to the TypeScript so the
two can be read side by side:

| Here | Frontend |
|------|----------|
| `HomeDashboardStrategy` | `strategies/home/home-dashboard-strategy.ts` |
| `HomeOverviewViewStrategy` | `strategies/home/home-overview-view-strategy.ts` |
| `HomeAreaViewStrategy` | `strategies/home/home-area-view-strategy.ts` |
| `HomeMediaPlayersViewStrategy` | `strategies/home/home-media-players-view-strategy.ts` |
| `HomeOtherDevicesViewStrategy` | `strategies/home/home-other-devices-view-strategy.ts` |
| `CommonControlsSectionStrategy` | `strategies/usage_prediction/common-controls-section-strategy.ts` |
| `EntityFilter` | `common/entity/entity_filter.ts` |
| `HomeSummaryCalculator` | `cards/hui-home-summary-card.ts` (`_computeSummaryState`) |
| `LightViewStrategy` | `panels/light/strategies/light-view-strategy.ts` |
| `ClimateViewStrategy` | `panels/climate/strategies/climate-view-strategy.ts` |
| `SecurityViewStrategy` | `panels/security/strategies/security-view-strategy.ts` (without edit mode) |

A strategy takes a `HomeAssistantSnapshot` (the frontend's `hass`, reduced to what strategies read)
and returns the same configuration the frontend would, as `LovelaceValue`. That output goes through
`LovelaceParser` like any other dashboard, which is what keeps the native home comparable with the
web one card for card.

The home dashboard is two levels of strategy: the dashboard generates its list of views, and each
view generates its sections when it is opened (`LovelaceStrategyResolver.view(_:)`).

Reconciled against `home-assistant/frontend` `dev` as of 2026-12-16.

Two things differ from the frontend on purpose:

- Entities are walked in the order of their ids. The frontend walks them in the order the server
  sent them, which nothing outside the browser can reproduce.
- The words a strategy writes into the dashboard ("Areas", "Favorites") come from
  `HomeDashboardStrings`, which the app fills from its own translations. The frontend's are not
  available to the app.

## Building

```bash
cd Sources/HADashboardKit
swift build
```
