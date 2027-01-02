# HADashboardUIKit

Draws a parsed Home Assistant dashboard with SwiftUI.

It is the iOS renderer for [HADashboardKit](https://github.com/bgoncal/HADashboardKit)'s model,
built on the components of `HADesignSystemKit`. What a dashboard runs on while it is shown (the live
states, the actions its cards ask for, what an entity is called and reads as) is
[`HADashboardRuntimeKit`](https://github.com/bgoncal/HADashboardKit/blob/main/Docs/HADashboardRuntimeKit.md), which this package re-exports and every
other renderer shares. It knows nothing of the app that shows it: it compiles alone, without the
app's `Shared` framework, and what it needs from an app is handed to it.

## What an app hands over

Everything goes through `DashboardContext`, the object a dashboard's views read from the
environment.

| What | How | Why it is the app's |
|------|-----|---------------------|
| Words | `DashboardStrings` | The renderer has no translations. English defaults, for previews and tests. |
| An entity's icon | `DashboardEntityDescriber` | The app knows the icon font and each server's component icons. |
| How things are written | `DashboardWording` | The user's language and formats (`frontend/get_user_data`, key `language`), the server's translations (`frontend/get_translations`), its units and its time zone, as they came. |
| Icon names | `DashboardIconNames.normalize` | The app knows the icons the font has renamed. |
| The server | the context's closures (`perform`, `loadImageData`, `loadHistory`, `loadStateHistory`, `loadLogbook`, `forecasts`, for the pictures behind a page `loadRemoteImageData` (another host's, fetched with nothing of the server's along) and `resolveMediaAddress`, and for the statistics cards `loadStatisticsDuringPeriod`, `loadStatisticDuringPeriod`, `loadStatisticsMetadata`) | A card never talks to a server. It asks, and whoever shows the dashboard answers. |
| Energy cards | `\.dashboardEnergyCards`, which `HADashboardPanelsKit`'s `dashboardEnergyCards(host:)` sets | They read the energy dashboard's preferences and statistics, which the host of the built-in pages reads. Without it they are said not to be available. |
| States and registries | `context.states.update(_:)`, `context.update(hass:platformIcons:wording:)` | The app holds the connection. |
| Views only the app can draw | the environment's `dashboardWebFrame` (iframe cards), `dashboardCameraStream` (a camera's live stream in its details) and `dashboardAssistChat` (a chat with a conversation agent in its details) | Each needs the app's player, web view or Assist. Without them, a card says it has no native version, a camera shows its still fetched every few seconds, and a conversation agent offers Assist. |
| A to-do item's editor, a calendar event's details, a new event's editor | `dashboardTodoItemEditor`, `dashboardCalendarEventDetails`, `dashboardCalendarEventEditor` in the environment; `dashboardPanelsEditors()` of `HADashboardPanelsKit` sets the pages' own | The `todo-list` and `calendar` cards open what the to-do and calendar pages open. Without them an item's tap ticks it off and an event's tap opens its calendar. |
| A timer list's timers | `context.timerListTimers` (`timer_list/item/subscribe`, messages applied with `TimerListMessage.applying`) | The `timer-list` card follows them. |

```swift
let context = DashboardContext(strings: myStrings, describer: myDescriber)
context.connectRenderer()                // states animate, taps are felt
context.perform = { request in /* navigate, toggle, call an action */ }

DashboardViewScreen(view: view)          // one view of a dashboard, scrolling
    .environmentObject(context)

DashboardMoreInfoView(entity: context.states.observable(for: entityId), onClose: {})
    .environmentObject(context)          // an entity's details
```

## What is in it

- `DashboardContext+Renderer`, `DashboardEntityPresenter+Color`: where the runtime meets SwiftUI
  and the design system's theme: the animation a change of states is drawn with, the haptics, a
  picture's bytes as an image, and an entity's colour out of the runtime's terms.
- `DashboardCardView` and `Cards/`: one view per card type; the one switch from a card's type to
  its view. A type with no view gets a placeholder that says so.
- `Features/`: the controls a tile shows under its row.
- `MoreInfo/`: an entity's details, per domain, and the screens behind the buttons of their bar (`DashboardMoreInfoRoute`: history, settings, related, details, add to). A related entity's details are pushed onto the same stack, as the frontend's dialog opens them in itself. Those screens are drawn as the frontend draws them, with the design system's `HAGroupedList`, `HAListItem…`, `HAInput`, `HASelect` and `HASwitchToggleStyle`, not with the system's `List` and `Form`: the bar over them is the system's, what is under it is Home Assistant's.
- `Forms/`: a form drawn from its schema (`DashboardFormView`, the frontend's `ha-form`) and a field drawn for its
  selector (`DashboardSelectorView`, `ha-selector`), on the design system's fields. The entities, devices, areas and
  floors a field offers are the context's; labels and entries come from `\.dashboardSelectorSources`. A script's
  details ask for its fields with this form before it runs.
- `Layout/`: how big each card type is in a section's grid when its configuration does not say.
- `Vocabulary/`, `Entity/`, `Light/`: what the renderer adds to the runtime's rules in the design
  system's terms: a cover's shape, a light's favourite colours, the colours of a history timeline.

## Building and testing

The package uses UIKit and iOS-only SwiftUI, so it builds for an iOS destination:

```bash
bundle exec fastlane test_dashboards
```
