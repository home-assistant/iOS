---
name: ha-ios-ui
description: "SwiftUI and UIKit UI conventions for Home Assistant iOS. Use when building views, choosing SwiftUI vs UIKit, bridging with embeddedInHostingController(), building reusable components in the HADesignSystemKit package, checking a screen on iPhone Duo, iPad, Mac, large text sizes or right-to-left, adding accessibility labels, or following the one-struct-per-file, inline-body, and #Preview rules."
---

# UI Patterns

- **SwiftUI**: Preferred for new UI (settings, widgets)
- **UIKit**: Used in older code and where needed for platform APIs
- Use `View.embeddedInHostingController()` for SwiftUI-to-UIKit bridging (on the Mac, present the result with `presentSheet(_:)`; see the `ha-ios-macos` skill)
- View models are annotated with `@MainActor`
- Support both light and dark mode

## SwiftUI View Conventions

- **One struct per file**: whenever a new `View` struct is introduced, put it in its own file. Do not stack multiple view structs in one file.
- **Keep everything in `body`**: build the view's content inline inside `body`. Do not abstract portions out into separate reusable subviews (helper view structs or computed `some View` properties) just to break `body` up. Extract a new struct only when it is genuinely reused elsewhere, and when you do, it gets its own file (see above).
- **Always add a `#Preview`**: every SwiftUI view must ship with a preview so it can be checked quickly in Xcode.
- **Settings screens are a `SettingsList`**: a screen made of sections of settings rows uses `SettingsList` from `HADesignSystem` rather than `List`, so it draws as a grouped form on the Mac. A `List` stays for lists of data.
- **No navigation title under an Apple-like header**: when a screen's `List` or `SettingsList` opens with `AppleLikeListTopRowHeader`, that header is the screen's title, so do not also apply `.navigationTitle` — the two titles end up stacked once the header scrolls under the bar. Screens without the header (a "How it works?" explainer, say) still set `.navigationTitle` as usual.
- **Snapshot tests for new features**: any new feature that adds UI must include snapshot tests (see the `ha-ios-testing` skill).

## Check Every Layout

Before opening a PR that adds or changes a screen or sheet, check it in each of these. Most layout follow-up PRs came from one of them being skipped.

- **iPhone Duo**, closed and open. The open screen reserves an 84pt vertical bar strip on one side, so the horizontal insets are not symmetric.
- **iPad**, full screen and in a window, with the status bar shown and hidden.
- **Mac (Catalyst).**
- **An accessibility text size.** A sheet limited to the medium detent must scroll, or its buttons end up out of reach.
- **Right-to-left.** Use leading/trailing edges; `.offset(x:)` and physical left/right padding do not flip.

On an ordinary screen, apply `ignoresSafeArea` to the background only, not to the content. Screens that are meant to fill the display (a camera or video player, kiosk mode, a full-screen overlay) may apply it to their content, and keep their controls inside the safe area.

## Mac and iPad Are Platforms of Their Own

- Present a screen the way the existing flow does on that platform. If a presenter pushes a page on Catalyst instead of showing a sheet, new screens in that flow do the same.
- Don't offer what the platform hides or can't do: a settings search entry for a row hidden on Catalyst, an Apple Watch action on iPad.
- Tests that depend on the platform set `Current.isMac` explicitly instead of relying on the default.

## Accessibility

- An icon-only control has an `accessibilityLabel`.
- A control whose state is shown only by its glyph or color (repeat, shuffle, mute, a toggle) exposes that state with `accessibilityValue`.
- A slider the user can't change is not adjustable to VoiceOver.

## Design System & Reusable Components (`HADesignSystemKit`)

Reusable, app-agnostic UI lives in the **`HADesignSystemKit`** Swift package ([bgoncal/HADesignSystemKit](https://github.com/bgoncal/HADesignSystemKit), a remote dependency developed in its own repository: change it there and move the pinned commit here), **not** in `Sources/App`. `Shared` re-exports it (`@_exported import HADesignSystemKit`), so anything that already does `import Shared` sees the design system with no extra import.

- **Build new reusable components in the package, not the app.** Buttons, cards, inputs, controls, indicators, sheets, tokens, colors, and styles belong in `HADesignSystemKit`. Only genuinely one-off, app-specific views stay in `Sources/App`.
- **Keep package code app-agnostic.** No `Current` (the World), no `L10n` product copy, no `Server`/app models. Inject text, colors, and data through `init` parameters instead, and hand controls back to the caller as `(AnyView) -> AnyView` closures when what a tap does is the app's business. (This is why a few still-coupled components remain in `Shared` for now.) `MaterialDesignIcons` is fine — the package depends on `HAIconicKit` — but app assets are not, so images such as the Home Assistant logo are injected as `Image` parameters.
- **Guard iOS-only code.** The package also builds for watchOS and SPM has no per-file target membership, so wrap components using iOS-only APIs (UIKit `UIScreen`, `UIColor.label`, etc.) in `#if !os(watchOS)`.
- **Semantic colors are code-defined** in `Color+Semantic.swift` on `ShapeStyle where Self == Color` (so both `Color.haPrimary` and `.foregroundStyle(.haPrimary)` resolve). Add new semantic colors there, not to an asset catalog.
- **Register every new component in `DesignSystemComponent`** (categorized via `ComponentCategory`) so it shows up in `ComponentsLibraryView`, the in-app components explorer/glossary.

### Widgets are components too

Every widget's *drawing* lives in HADesignSystemKit's `Sources/Widgets` — tiles and their grid/container, Assist, Calendar, To-do, Energy (including the chart), Gauge and Details. `Sources/Extensions/Widgets` keeps everything the design system cannot own: timeline providers, `AppIntent`s, deep links, `Current`, and `L10n`.

- **Draw in the package, act in the extension.** A widget maps its entry onto the design system's plain models (`WidgetTileModel`, `WidgetCalendarEventModel`, `WidgetTodoItemModel`, `WidgetEnergyStatModel`, `WidgetEnergyChartPoint`) and passes closures that wrap the rendered content in a `Button(intent:)` or a `Link`. `WidgetTileInteraction` is the worked example.
- **Pass `WidgetFamily` explicitly.** Package components take the family as a parameter rather than reading `@Environment(\.widgetFamily)`, which only exists inside a widget extension.
- **Layout numbers live in `WidgetTileLayout`.** How many tiles a family holds, how they are arranged, and which `WidgetTileSizeStyle` results. `WidgetFamilySizes` in the extension just forwards to it.
- **Register every new widget component in `WidgetGalleryItem`** so it shows up in `WidgetsGalleryView`, which draws each widget at the real size of every family it supports, with mocked data from `WidgetTileSampleData`, `WidgetCalendarSampleData` and `WidgetEnergySampleData`.
