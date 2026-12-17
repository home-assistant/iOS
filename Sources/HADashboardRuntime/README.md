# HADashboardRuntime

What a Home Assistant dashboard runs on while something shows it, with nothing in it about how it
is drawn: the live states, the registries, what a tap asks for, what a visibility condition is
checked against, and what an entity is called, reads as and looks like.

It is the part every renderer shares. `HADashboardUI` draws with it in SwiftUI on a phone; a watch,
a car screen or a widget draws its own way from the same context. It imports no UI framework and
no design system, builds for iOS, watchOS, tvOS and visionOS, and a lint rule and a test keep it
that way.

```
HADashboardKit (parser) ─┐
HADashboardStrategies ───┼─▶ HADashboardRuntime ─▶ HADashboardUI (SwiftUI, iOS)
HAEntityDisplay ─────────┘                      ─▶ the next renderer
```

## What a host hands over

Everything goes through `DashboardContext`. A card never talks to a server: it asks the context,
and whoever shows the dashboard answers.

| What | How |
|------|-----|
| Words | `DashboardStrings` (English defaults, for previews and tests) |
| An entity's icon | `DashboardEntityDescriber`, and `DashboardIconNames.normalize` for names the font renamed |
| How things are written | `DashboardWording`: the user's language and formats, the server's translations, units and time zone |
| States | `context.states.update(_:)` |
| Registries | `DashboardServerData` reads the server's answers; `context.update(hass:platformIcons:wording:)` takes its snapshot |
| The server | the context's closures: `perform`, `loadImageData`, `loadHistory`, `loadStateHistory`, `loadLogbook`, `forecasts`, and the ones behind an entity's own screens |

## What a renderer hooks into

| What | How |
|------|-----|
| Moving its views with a change of states | `context.states.transaction` wraps every change |
| Making an action felt | `context.feedback` |
| An entity's colour | `presenter.themedColor(entity:override:)` answers in the terms a theme reads (`DashboardEntityColor`); the renderer's theme turns them into a colour |

`HADashboardUI` does all three in `DashboardContext.connectRenderer()`.

## What is in it

- `DashboardContext`, `DashboardStateStore`, `DashboardEntityObservable`: the context, and the
  states as one entity (a card observes its own, so a sensor that reports every second redraws
  one tile) or as a throttled revision for what counts across many.
- `DashboardActionRequest` and its companions: what a tap becomes once the action's own details
  are settled (`context.run`), for the host to carry out.
- `DashboardEntityPresenter`: an entity's name from the registries, the line about its state
  (written by `HAEntityDisplay`, the port of the frontend's formatting), its icon and its colour.
- `Server/`: `DashboardServerData`, what the home dashboard is generated from as the server
  answered it, and the names of what the frontend saves for a user.
- `Entity/`, `Cover/`, `Fan/`, `Media/`, `Vacuum/`, `Valve/`, `WaterHeater/`, `Weather/`,
  `LawnMower/`: the frontend's rules for one kind of entity, as plain functions with tests.
- `Vocabulary/`: the fixed sets of names shared with the server, as enums.

## Building and testing

`HAIconic`, the icon font's names, needs UIKit, so the package builds for a device platform, not
for the Mac that hosts the build:

```bash
cd Sources/HADashboardRuntime
xcodebuild build -scheme HADashboardRuntime -destination "generic/platform=watchOS Simulator"
xcodebuild test -scheme HADashboardRuntime -destination "platform=iOS Simulator,name=<a simulator>"
```
