# HADashboardStrategies

A port of the Home Assistant frontend's dashboard strategies: the code that generates the built-in
dashboards (Home, and its Lights, Climate, Security and Maintenance summaries) from a home's registries.

A generated dashboard has no configuration on the server: the frontend builds it in the browser.
This package builds the same configuration, as `HADashboardValue`, and hands it to the parser of
[HADashboardKit](https://github.com/bgoncal/HADashboardKit) like any other dashboard. The parser
knows nothing of this package.

It has no UI and knows nothing about the app: no `Current`, no `L10n`, no HAKit. Its only
dependency is `HADashboardKit`.

```swift
let resolver = HADashboardStrategyResolver(hass: snapshot, strings: strings)
let dashboard = resolver.homeDashboard(options: options)   // the list of views
let view = resolver.view(dashboard.views[0])               // one view, generated when opened
let lights = resolver.summaryView(panel: "light")          // a summary panel
```

## What is in it

- `Sources/HomeAssistant`: `HomeAssistantSnapshot`, the frontend's `hass` reduced to what
  strategies read (states, the entity, device, area and floor registries, the user, energy
  preferences), each read from the shape the server sends it in.
- `Sources/Strategy`: the strategies, kept close to the TypeScript so the two can be read side by
  side, and what they share (`EntityFilter`, the tables of `HomeSummary`, which features an entity
  supports, when a security alert counts as active).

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
| `MaintenanceViewStrategy` | `panels/maintenance/strategies/maintenance-view-strategy.ts` |

A strategy takes a `HomeAssistantSnapshot` and returns the same configuration the frontend would.
The home dashboard is two levels of strategy: the dashboard generates its list of views, and each
view generates its sections when it is opened (`HADashboardStrategyResolver.view(_:)`).

Reconciled against `home-assistant/frontend` `dev` as of 2026-12-16.

Two things differ from the frontend on purpose:

- Entities are walked in the order `HomeAssistantSnapshot.entityOrder` gives, which the caller
  reads from the server (`get_states` answers in the order the frontend receives its states in).
  Without it they are walked in the order of their ids.
- The words a strategy writes into the dashboard ("Areas", "Favorites") come from
  `HomeDashboardStrings`, which the caller fills from its own translations. The frontend's are not
  available outside it.

## Building

```bash
cd Sources/HADashboardStrategies
swift build
```
