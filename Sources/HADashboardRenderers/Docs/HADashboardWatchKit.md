# HADashboardWatchKit

Draws a parsed dashboard on an Apple Watch. It is the counterpart of `HADashboardUIKit` (touch) and
`HADashboardTVKit` (a remote): all three sit on `HADashboardRuntimeKit`, so an entity has the same name,
state and colour on each.

```swift
import HADashboardWatchKit

WatchDashboardView(view: view)
    .environmentObject(context)          // the runtime's DashboardContext
    .environment(\.watchDashboardNavigation, WatchDashboardNavigation { path in pages.contains(path) })
    .environment(\.watchDashboardEntityUpdates, WatchDashboardEntityUpdates(start: ask, stop: stopAsking))
    .environment(\.watchDashboardSummaryUpdates, WatchDashboardSummaryUpdates(start: count, stop: stopCounting))
    .environment(\.watchDashboardIsWaiting, isShowingWhatWasSaved)
```

Whoever shows it feeds the `DashboardContext` its states and carries out what the cards ask through
`context.perform`: opening an entity's controls, going to a page, calling the server.

**A watch has no WebSocket.** watchOS does not let an app open one, so nothing here expects a subscription
or a command only answered over it. The registries a home is generated from have to come from somewhere
else (in the Home Assistant app, from the iPhone); states and actions have REST endpoints.

Asking for every state of a home is slow on a watch, so the views say which entities they are about while
they are on screen, through ``WatchDashboardEntityUpdates``. The host asks for those often, writes each
with ``DashboardStateStore/update(_:)-(HAEntity)``, and marks one it hasn't heard of in a while with
``DashboardStateStore/setStale(_:entityId:)``, which puts a badge on it.

What counts across the home (the summaries) reads too many entities to ask for one by one. A summary says
when it is on screen through ``WatchDashboardSummaryUpdates``, for the host to ask for the states it reads
in one go while it is, and to leave them alone once it is scrolled away. It goes by
``DashboardStateStore/isStale``. Which entities there are still takes all of the states, now and then.

**Until the dashboard can be drawn**, ``WatchDashboardSkeletonView`` stands in for it: tiles with nothing
on them, under the host's own header. A host that kept the states of the last launch draws the dashboard
from them at once and sets `watchDashboardIsWaiting` until the server answers: the dashboard is then drawn
without colour, as the iOS renderer does, and each entity is written over as its state comes.

**Holding an entity** asks what the host sets as `watchEntityHoldPrompts`: a ``WatchHoldPrompt`` for the
entity, or nothing. The app offers to add an area's entities to the watch's favorites with it. Rows the host
draws itself ask the same with `watchHoldPrompt(entityId:)`, around buttons that have the
`watchHoldableButtonStyle()`. A row that is not about an entity says itself what to ask, with
`watchHoldPrompt(_:)`, as the app's favorites do, and one that is not a button is `watchHoldable()`.

## How it differs from the iOS renderer

- **A card about one entity is a tile as wide as the screen**, whichever type of card it is. As in the
  browser, its icon acts and the rest opens the entity's controls. An icon that acts is in a circle.
- **What leads to a page is half as wide**: areas, summaries and shortcuts.
- **What has no place on a watch is left out**, with its heading, rather than named in its place: maps,
  graphs, web pages, custom cards. So is a shortcut to a page there is not
  (``WatchDashboardNavigation``). A summary stays while it has something to say.
- **It has no design system**: colours come from the server's theme through the runtime's `ThemeEngine`,
  and the few components are in `Components/`.

`WatchDashboardCardView` is the one switch from a card's type to its view. Every file is inside
`#if os(watchOS)`, which keeps the package building for the other platforms.

## Tests

They only build for watchOS, so they are in the watch app's test bundle (`Tests/WatchAppTests/Dashboard`):

```bash
bundle exec fastlane test_watch
```
