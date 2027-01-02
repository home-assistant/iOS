# AI Agent Instructions for Home Assistant iOS

This is the router for AI coding agents (LLMs) working on the Home Assistant for Apple Platforms codebase. Detailed guidance lives in modular skills under [`.agents/skills/`](.agents/skills). Load the skill that matches your task instead of reading everything up front.

Home Assistant for Apple Platforms is a native Swift companion app for [Home Assistant](https://www.home-assistant.io/) home automation. The primary user interaction is through a `WKWebView` displaying the Home Assistant web frontend, with native features for notifications, sensors, location tracking, widgets, CarPlay, Apple Watch, and more.

- **Language**: Swift 5.8+
- **Platforms**: iOS, watchOS, tvOS, macOS (native, with the Catalyst build kept until it is retired), CarPlay
- **Build System**: Xcode 27.0+, Swift Package Manager
- **Project**: Open `HomeAssistant.xcodeproj` directly (dependencies are managed via Swift Package Manager)

## Non-Negotiable Conventions

These apply to every change, even if you don't load the matching skill:

- **One type per file**: each `struct`/`class`/`enum` lives in its own file named after the type — never stack multiple top-level types (especially SwiftUI `View` structs) in one file. Small `private` helper types nested inside the type are the only exception. Every SwiftUI view ships with a `#Preview`. See [`ha-ios-ui`](.agents/skills/ha-ios-ui/SKILL.md) for the full UI rules.
- **No navigation title under an Apple-like header**: a screen whose `List` or `SettingsList` starts with `AppleLikeListTopRowHeader` already shows its title in that header, so it must not also set `.navigationTitle`. Two titles stack as the user scrolls.
- **SwiftUI confirmations stay on the trigger**: always apply `.confirmationDialog`, or a modifier that wraps one, directly to the `Button` or row it is about, never to a parent `List`, `Form`, `Section`, stack or page. Since iOS 26 the dialog is a popover whose arrow points at the view it is attached to, so on a container it shows up in the middle of nowhere. A question asked from a row's menu or swipe action goes on that row, with a binding that is only true for that row's item, and the swipe action has no `.destructive` role, which would take the row away before the answer. A question about unsaved changes goes on the close or back button.
- **TestFlight gating is `Current.isTestFlight`, and always paired with an ungating PR**: `Current.isTestFlight` is the only supported way to limit a feature to beta builds — never add a bespoke flag, build setting, or `#if` for it. Every change that puts a feature behind that gate must be accompanied by a parallel draft PR that removes the gate, so shipping the feature to everyone is a one-click merge. See [`ha-ios-workflow-ci`](.agents/skills/ha-ios-workflow-ci/SKILL.md) for the full procedure.
- **User-facing changes ship with a documentation draft PR**: any change that adds a feature, changes how one behaves, or removes something the docs describe is accompanied by a draft PR in [home-assistant/companion.home-assistant](https://github.com/home-assistant/companion.home-assistant), linked from the app PR's `Documentation:` line. Beta-only features are marked `<span class='beta'>BETA</span>` there. Bug fixes that restore documented behavior and internal-only changes need no docs PR. See [`ha-ios-workflow-ci`](.agents/skills/ha-ios-workflow-ci/SKILL.md) for when it is needed and how to prepare it.
- **Every serialized enum has an `unknown` case**: any `enum` that is `Codable`, `Decodable`, `Encodable`, or read out of `HAData` (a `HADataDecodable` model, or a field decoded from one) declares a case named `unknown` and decodes anything unmapped into it instead of throwing. The server, the frontend, and newer app builds add values we have not seen, and one unmapped string must never fail the whole payload. Give the enum an `init(from:)` that falls back to `.unknown`, and when mapping a `HAData` field write `Type(rawValue:) ?? .unknown`. See [`ha-ios-code-style`](.agents/skills/ha-ios-code-style/SKILL.md) for the idiom.
- **Every sensor is opt-in, always listed, and asks for its own permission**: nothing reports until the user switches it on, so never add a sensor to a default-on list and never make installing an update start reporting something new (`SensorRegistry.legacyEraSensorIDs` is frozen at the release that introduced the allowlist, which is what keeps a new sensor out of the upgrade path; a new ID belongs in `WebhookSensorId` alone). A `SensorProvider` must still list its sensor when it cannot read one, reporting the state as `unavailable` rather than erroring out, because an errored provider drops out of the sensors list and takes the row that switches it on with it. Where a sensor needs an iOS permission, map its ID in `SensorPermission.required(forSensorUniqueID:)` so switching it on is what prompts for that permission. Only a device that can never produce the sensor is an error. Classify every new sensor in `SensorEntityCategory.category(forSensorUniqueID:)` — its switch is exhaustive, so adding a `WebhookSensorId` case without deciding won't compile — and never set `entityCategory` where the sensor is built. Enablement is per server — `Current.sensors.isEnabled(uniqueID:for:)` for what a given server receives, `isEnabledForAnyServer(uniqueID:)` for device-level work that happens once however many servers the values reach — and a server the user adds starts with nothing enabled, so never seed a new server from another one's selection.
- **A sensor never repeats another sensor's value as an attribute**: when a value already has its own sensor, do not also put it in another sensor's attributes. Automations and dashboards read it from that sensor, and each copy is one more value to keep in sync and one more payload sent on every update.
- **An App Intent people can pick in Shortcuts is public API**: everything the Shortcuts app shows for it (title, description, parameters, entity and enum names) is user friendly and localized, with a key in `en.lproj/Localizable.strings`, and no two actions duplicate each other. Never delete, rename or change the parameters of one that shipped: deprecate it with `DeprecatedAppIntent` and keep it working. Making an entity query listable (`EnumerableEntityQuery`, `EntityPropertyQuery`) adds a "Find" action to Shortcuts that cannot be deprecated later. Every PR that adds, updates or removes an App Intent, an entity or enum type people see in Shortcuts, or a "Find" action a listable query causes, lists those changes in its description. See [`ha-ios-app-intents`](.agents/skills/ha-ios-app-intents/SKILL.md).
- **A string the frontend has is never copied**: when the app shows something the Home Assistant frontend also shows, use the frontend's string through `FrontendStrings` instead of adding a replica to `Localizable.strings`. It is already translated, and a copy has to be translated again in every language. If its key is not in the app yet, it has to be linked to iOS in Lokalise first. See [`ha-ios-localization`](.agents/skills/ha-ios-localization/SKILL.md#strings-the-frontend-already-has).
- **Go through the pre-PR checklist before opening or updating a PR**: it is in [`ha-ios-workflow-ci`](.agents/skills/ha-ios-workflow-ci/SKILL.md#pre-pr-checklist) and covers the mistakes that most often needed a follow-up PR or a review round: the Mac build, layouts on iPhone Duo, iPad and Mac, tests that pass without the change, snapshot references, upgrades from the previous version, and the docs link.

## Skills

| Skill | Load it when you are… |
|-------|-----------------------|
| [`ha-ios-architecture`](.agents/skills/ha-ios-architecture/SKILL.md) | Starting in the repo, deciding where code lives across targets, using the global `Current` (World pattern), or setting up dependencies and code signing |
| [`ha-ios-webview`](.agents/skills/ha-ios-webview/SKILL.md) | Working on `WebViewController`, the JavaScript external message bus, custom URL schemes, or deep links into the frontend |
| [`ha-ios-magicitem`](.agents/skills/ha-ios-magicitem/SKILL.md) | Adding or changing `MagicItem` types or actions shared by Widgets, Watch, CarPlay, and App Shortcuts |
| [`ha-ios-app-intents`](.agents/skills/ha-ios-app-intents/SKILL.md) | Adding, changing, hiding, deprecating or removing an App Intent, entity, enum or entity query, making an entity list show up as a "Find" action in Shortcuts, writing intent copy, or listing those changes in a PR description |
| [`ha-ios-localization`](.agents/skills/ha-ios-localization/SKILL.md) | Adding or changing user-facing strings, reusing the frontend's strings in native screens, using `L10n`, or dealing with Lokalise translations |
| [`ha-ios-code-style`](.agents/skills/ha-ios-code-style/SKILL.md) | Writing or formatting Swift, declaring an enum that is `Codable` or decoded from `HAData`, running SwiftFormat/SwiftLint, referencing SF Symbols or Material Design icons, logging, or using `with()` |
| [`ha-ios-concurrency`](.agents/skills/ha-ios-concurrency/SKILL.md) | Writing async/await, actors, or Combine, deciding whether to touch PromiseKit, writing a store several processes share, holding a background task assertion, or calling the server via HAKit |
| [`ha-ios-persistence`](.agents/skills/ha-ios-persistence/SKILL.md) | Adding or migrating a persistent model, or choosing between GRDB, Realm, and UserDefaults |
| [`ha-ios-push-live-activities`](.agents/skills/ha-ios-push-live-activities/SKILL.md) | Implementing or fixing push notifications or Live Activities across the local-push and remote-push flows |
| [`ha-ios-ui`](.agents/skills/ha-ios-ui/SKILL.md) | Building UI, choosing SwiftUI vs UIKit, checking a screen on iPhone Duo, iPad, Mac, large text or right-to-left, or following the one-struct-per-file, inline-body, and `#Preview` rules |
| [`ha-ios-testing`](.agents/skills/ha-ios-testing/SKILL.md) | Writing unit or snapshot tests, or mocking dependencies by overriding `Current` |
| [`ha-ios-workflow-ci`](.agents/skills/ha-ios-workflow-ci/SKILL.md) | Preparing a change for commit or a PR, gating a feature behind TestFlight, opening the matching documentation draft PR, or understanding the CI gates that must pass before merge |
| [`ha-ios-macos`](.agents/skills/ha-ios-macos/SKILL.md) | Touching `#if os(macOS)` code, giving UIKit code an AppKit counterpart, presenting a SwiftUI screen from AppKit, adding a Mac window, menu or sheet, or building and running the native Mac app |
| [`ha-ios-skill-maintenance`](.agents/skills/ha-ios-skill-maintenance/SKILL.md) | Adding, editing, or reorganizing these skills, or updating this router |

## Additional Resources

- [Home Assistant contributor docs (Apple)](https://contributors.home-assistant.io/companion/apple/)
- [Contributing Guidelines](CONTRIBUTING.md)
- [Point-Free: How to Control the World](https://www.pointfree.co/blog/posts/21-how-to-control-the-world)

## AI policy

This project follows the [Open Home Foundation AI Policy](AI_POLICY.md).
Autonomous contributions are not accepted: a human must review, understand,
and be able to explain every change before it is submitted. Do not open
issues or pull requests autonomously, and do not post comments on behalf of
a user without their review.
