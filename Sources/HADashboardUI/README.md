# HADashboardUI

Draws a parsed Home Assistant dashboard with SwiftUI, and holds what a dashboard runs on while it
is shown: the live states, the actions its cards ask for, and the names of the things it talks
about.

It is a renderer for [HADashboardKit](https://github.com/bgoncal/HADashboardKit)'s model, built on
the components of `HADesignSystem`. It knows nothing of the app that shows it: it compiles alone,
without the app's `Shared` framework, and what it needs from an app is handed to it.

## What an app hands over

Everything goes through `DashboardContext`, the object a dashboard's views read from the
environment.

| What | How | Why it is the app's |
|------|-----|---------------------|
| Words | `DashboardStrings` | The renderer has no translations. English defaults, for previews and tests. |
| An entity's icon | `DashboardEntityDescriber` | The app knows the icon font and each server's component icons. |
| How things are written | `DashboardWording` | The user's language and formats (`frontend/get_user_data`, key `language`), the server's translations (`frontend/get_translations`), its units and its time zone, as they came. |
| Icon names | `DashboardIconNames.normalize` | The app knows the icons the font has renamed. |
| The server | the context's closures (`perform`, `loadImage`, `loadHistory`, `loadStateHistory`, `loadLogbook`, `forecasts`) | A card never talks to a server. It asks, and whoever shows the dashboard answers. |
| States and registries | `context.states.update(_:)`, `context.update(hass:platformIcons:wording:)` | The app holds the connection. |

```swift
let context = DashboardContext(strings: myStrings, describer: myDescriber)
context.perform = { request in /* navigate, toggle, call an action */ }

DashboardViewScreen(view: view)          // one view of a dashboard, scrolling
    .environmentObject(context)

DashboardMoreInfoView(entity: context.states.observable(for: entityId), onClose: {})
    .environmentObject(context)          // an entity's details
```

## What is in it

- `DashboardContext`, `DashboardStateStore`, `DashboardEntityObservable`: what a dashboard runs
  on. A card observes its own entity, so a sensor that reports every second redraws one tile.
- `DashboardEntityPresenter`: what a card shows of an entity. Its state, attributes and numbers
  are written by `HAEntityDisplay`, the port of the frontend's formatting, and its colour and
  whether it counts as active by the ports in `Entity/` (`state_color.ts`, `state_active.ts`), so
  a tile reads and looks as it does in the browser.
- `Entity/`, `Media/`, `Fan/`, `Light/`, `WaterHeater/`: the frontend's rules for one kind of
  entity, as plain functions with tests: which buttons a media player has, a fan's speeds, a
  light's default favourite colours.
- `DashboardCardView` and `Cards/`: one view per card type; the one switch from a card's type to
  its view. A type with no view gets a placeholder that says so.
- `Features/`: the controls a tile shows under its row.
- `MoreInfo/`: an entity's details, per domain, and the screens behind the buttons of their bar (`DashboardMoreInfoRoute`: history, settings, related, details, add to). Those screens are drawn as the frontend draws them, with the design system's `HAGroupedList`, `HAListItem…`, `HAInput`, `HASelect` and `HASwitchToggleStyle`, not with the system's `List` and `Form`: the bar over them is the system's, what is under it is Home Assistant's.
- `Layout/`: how big each card type is in a section's grid when its configuration does not say.
- `Vocabulary/`: the fixed sets of names the renderer shares with the server (alarm modes, light
  colour modes, groups of states, what each domain means to a dashboard), as enums.

## Building and testing

The package uses UIKit and iOS-only SwiftUI, so it builds for an iOS destination:

```bash
cd Sources/HADashboardUI
xcodebuild build -scheme HADashboardUI -destination "generic/platform=iOS Simulator"
xcodebuild test -scheme HADashboardUI -destination "platform=iOS Simulator,name=<a simulator>"
```
