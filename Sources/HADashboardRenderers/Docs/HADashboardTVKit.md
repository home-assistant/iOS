# HADashboardTVKit

Draws a parsed dashboard on an Apple TV. It is the counterpart of `HADashboardUIKit`, which draws for
touch: both sit on `HADashboardRuntimeKit`, so an entity has the same name, state and colour on either.

```swift
import HADashboardTVKit

TVDashboardView(view: view, theme: theme)
    .environmentObject(context)          // the runtime's DashboardContext

TVEntityDetailsView(entity: context.states.observable(for: "light.ceiling"), theme: theme)
    .environmentObject(context)
```

Whoever shows them feeds the `DashboardContext` its states and carries out what the cards ask through
`context.perform`. `TVDashboardStrings`, in the environment, takes the few words that are only the
television's, in the user's language.

## How it differs from the iOS renderer

- **Everything is made for focus.** A card about one entity is a tile, whichever type of card it is.
  The rest of what it offers is in the entity's details, where every control is a round button, a value
  moved in steps or a menu (`TVEntityControls`): a slider is no use to a remote. The modes an entity
  can be in come from the runtime's `ModeSelectFeature`, as for the card features.
- **Selecting a tile is the tap on its icon**, holding Select opens the entity's details. A light or a
  scene acts at once (`Domain.actsWhenSelected`); a lock, a cover or a thermostat, whose icon does
  nothing by itself, opens its details either way. Nothing on a tile says it can be held:
  `FocusedValues.tvTileActsWhenSelected` tells when to give a hint, and
  `EnvironmentValues.tvTileWasHeld` when to stop. A tile is a `TVHoldableCard`, since a `Button` on tvOS
  never reports a long press.
- **Sections are the whole width of the screen**, one under the other, on a grid of 24 columns, twice
  the browser's: a tile is a quarter of the screen.
- **Custom cards are left out**, since only a browser runs their code. `tvShowsCustomCards`, in the
  environment, puts a placeholder in their place. A card of the frontend's own that has no view here yet
  always has one.
- **A sidebar has no side to be on.** A view that has its sidebar's content among its sections for a
  narrow screen, as the home has its summaries, shows it there. Any other sidebar comes last.
- **A card that only shows something takes focus too.** A page scrolls to whatever has it, so what
  could not take it might never come on screen.
- **What has focus is white, on a light theme too**, where it is told by its size and its shadow. Cards of a
  light theme have a thin line around them (`TVCardBackground`), being nearly the colour of the page.
- **The area the television is in** can be given to the home (`TVFeaturedArea`), which shows it under the
  summaries in two rows at most, from each kind of thing in turn.
- **A page has the frontend's background behind it** (`TVPageBackground`): the view's own, the dashboard's, or
  the theme's. A picture is blurred at the top (`TVBlurredBackgroundView`) and has a black layer over it on
  every theme, and what is written on the page itself rather than on a card (`onPage()`) is then light.
  Gradients and colours are drawn as they are.
- **A picture keeps its look in focus** and gets a border (`TVCardFocus.border`), where a tile turns light.
  What is on a picture is a `TVPictureControl`, whose name is in a bubble over it while it has focus.
- **The energy cards of a page share a period** (`TVEnergyCollections`, one collection for each
  `collection_key`), which the `energy-date-selection` card moves. A collection reads the statistics once for
  all of its cards, and again every five minutes. What the cards say is worked out by the shared runtime; the
  flow diagrams are `EnergySankey` (`EnergySankey.energy`, `.resource`, `.power` and `.flow` for the six cards),
  which any other renderer can draw too, and the power profile is `EnergyPowerProfile`.
- **A graph is one stop.** Every graph card makes a `TVGraph` of what the server answers and hands it to
  `TVGraphCard`, which draws it and opens it over the whole screen (`TVGraphDetailsView`): there left and
  right move a line through time, the values at that moment are written large, and up goes to other ranges.
- **On a floor plan the card moves the focus itself** (`TVFocusMove`). The system only looks straight ahead,
  and the elements of a picture are rarely in line with each other.
  A press is reported after the system has moved the focus, so a card that moves it as well has to remember
  where the last press left it, or it takes two steps for one.
- **Pages are not lazy.** A lazy stack guesses the height of what it has not drawn, and the page then
  moves under the focus.
- **It has no design system.** `HADesignSystemKit` is not built for tvOS. Colours come from the
  server's theme through the runtime's `ThemeEngine`; the few components are in `Components/`.

A card there is no view for says so in its place, by its type. `TVDashboardCardView` is the one switch
from a card's type to its view.

Every file is inside `#if os(tvOS)`, which keeps the package building for the other platforms.

## Tests

They are in the TV app's test bundle (`Tests/TV/Dashboard`):

```bash
bundle exec fastlane test_tvos
```
