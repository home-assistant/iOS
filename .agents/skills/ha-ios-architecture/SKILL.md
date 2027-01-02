---
name: ha-ios-architecture
description: Home Assistant iOS project layout, build setup, and the "World" dependency-injection pattern. Use when starting work in the repo, deciding where code lives across targets (App, Shared, Watch, CarPlay, Extensions), accessing dependencies through the global `Current`, setting up dependencies and code signing, or changing anything an existing install or an older Home Assistant server depends on.
---

# Architecture & Project Layout

Home Assistant for Apple Platforms is a native Swift companion app for [Home Assistant](https://www.home-assistant.io/) home automation. The primary user interaction is through a `WKWebView` displaying the Home Assistant web frontend, with native features for notifications, sensors, location tracking, widgets, CarPlay, Apple Watch, and more.

- **Language**: Swift 5.8+
- **Platforms**: iOS, watchOS, tvOS, macOS (native, with the Catalyst build kept until it is retired; see the `ha-ios-macos` skill), CarPlay
- **Build System**: Xcode 27.0+, Swift Package Manager
- **Project**: Open `HomeAssistant.xcodeproj` directly (dependencies are managed via Swift Package Manager)

## Getting Started

### Install Dependencies

```bash
bundle install
```

> Third-party dependencies are managed via Swift Package Manager (SPM) and resolved automatically by Xcode. `bundle install` installs the Ruby tooling (Fastlane) used for linting, testing, and CI.

### Code Signing (for device builds)

Create `Configuration/HomeAssistant.overrides.xcconfig` (git-ignored):

```
DEVELOPMENT_TEAM = YourTeamID
BUNDLE_ID_PREFIX = some.bundle.prefix
```

For the project's own team, the targets that need a profile by name have it in the xcconfig files, never in the Xcode project: `CODE_SIGN_STYLE_QMQYCKL255_<target>` and `PROVISIONING_PROFILE_SPECIFIER_QMQYCKL255_<target>` in `HomeAssistant.debug.xcconfig` (`Local Developer: Main App`, `Local Developer: Push Provider`, `Local Developer: TV App`), and `iOS App Store - <target>` or `tvOS App Store - <target>` in `HomeAssistant.release.xcconfig`. A development profile only works on the devices it lists, so an Apple TV has to be registered with the team and added to `Local Developer: TV App`.

## Project Structure

```
Sources/
├── App/              # Main iOS app target
├── Shared/           # Shared code across all platforms
├── Watch/            # watchOS-specific code
├── WatchApp/         # watchOS app target
├── TVApp/            # tvOS app target
├── TVShared/         # The tvOS app's own half of `Shared`
├── TVTopShelf/       # The tvOS app's Top Shelf extension
├── HADevicePairing/  # Local package: signing an Apple TV or Apple Watch in with an iPhone
├── HADashboardRenderers/  # Local package: what draws the native dashboards, one library per kind of screen
├── MacBridge/        # AppKit-only code: a bundle loaded by the Catalyst app, compiled into Shared natively
├── CarPlay/          # CarPlay integration
├── Extensions/       # App Extensions (widgets, notifications, intents)
├── Improv/           # Improv BLE provisioning
├── PushServer/       # Push notification server communication
├── SharedPush/       # Shared push notification handling
├── SharedTesting/    # Shared testing utilities
├── Thread/           # Thread network support
├── Launcher/         # App launcher helper
Tests/
├── App/              # App-level tests
├── Shared/           # Shared module tests
├── TV/               # tvOS app tests
├── UI/               # UI tests
├── Widgets/          # Widget tests
├── Mocks/            # Mock objects for testing
Configuration/        # Xcode build configuration files
fastlane/             # Fastlane automation (build, test, deploy)
Tools/                # Build tools, icon generation
```

### Login and tokens live in `HAAuthKit`

The login and token layer (login page address, token exchange, refresh and revoke, token storage, `HATokenManager`, and the login web view in `HAAuthKitUI`) is the [HAAuthKit](https://github.com/bgoncal/HAAuthKit) package, a remote dependency with no dependencies of its own that other projects use as is. `HANetworking` does not know it exists: the two are put together in `Sources/Shared/API/Authentication` (`TokenManager`, `AuthenticationAPI`), which is where the app plugs in its own pieces (the server's stored token, the Alamofire session with its TLS trust and client certificates, the re-authentication prompt, logging), and in the onboarding login view model. `TokenInfo` stays HANetworking's own type, converted to and from `HATokenInfo` at that boundary. A change to the rules themselves (when a token is refreshed, what a refusal means) belongs in the HAAuthKit repository, with its tests, followed by a version bump of the package reference in the Xcode project.

### Native dashboards: `HADashboardKit`, `HADashboardStrategiesKit` and the native home

A dashboard drawn natively goes through seven layers, and each has one home:

- **[HADashboardKit](https://github.com/bgoncal/HADashboardKit)** (remote package, pinned to a commit in the Xcode project) holds the layers that draw nothing (this one, the next two and `HADashboardRuntimeKit`); its `HADashboardKit` product (Foundation and Yams only) is the parser and nothing else: it reads a Lovelace configuration (YAML, the `lovelace/config` JSON, or one built in memory) into a typed model with `HADashboardParser`. It is feature agnostic and purpose agnostic: no drawing, no layout, no words, no server, no generated dashboards, and no notion of what the app can draw. What it has no model for is kept as `.unknown` with its `type` and `raw` configuration, for the reader to decide about. A new card type starts in that repository (its README lists the two steps), followed by moving the package reference in the Xcode project to the new commit; anything a renderer needs to know about that card (its size in a grid, its view) goes in the renderer.
- **`HADashboardStrategiesKit`** (a product of HADashboardKit, depends on the parser only) is the port of the frontend's dashboard strategies: `HADashboardStrategyResolver` generates the built-in home dashboard and its summary views from a `HomeAssistantSnapshot`, as configuration that goes through the parser like any other. Its README maps each strategy file to the frontend file it ports. The parser never imports it.
- **`HAEntityDisplayKit`** (a product of HADashboardKit, Foundation only, tested on the host with `swift test`) writes an entity the way the frontend does: a port of its `compute_state_display`, `compute_attribute_display`, number, date, time and duration formatting, and the rules of its `state-display` element (which pieces a tile shows, and when one is left out). It is fed the user's formats (`frontend/get_user_data`, key `language`), the server's translations (`frontend/get_translations`, categories `entity` and `entity_component`), its units and time zone, and the entity registry. Nothing else in the app words a state for a dashboard: a number, a date or a state name that reads differently from the browser is a bug there, fixed with a test taken from the frontend's own.
- **[HADesignSystemKit](https://github.com/bgoncal/HADesignSystemKit)** (remote package, with [HAIconicKit](https://github.com/bgoncal/HAIconicKit) and [HAVocabularyKit](https://github.com/bgoncal/HAVocabularyKit)) draws: the cards are the existing ports (`HATileCard`, `HAHeadingCard`…), laid out by `HADashboardGrid`.
- **`HADashboardRuntimeKit`** (a product of HADashboardKit, built for iOS, watchOS, tvOS and visionOS) is what a dashboard runs on while something shows it, and it draws nothing: the live states (`DashboardStateStore`), the registries as the server answers them (`DashboardServerData`), what a tap becomes (`DashboardContext.run` → `DashboardActionRequest`), what a visibility condition is checked against, and what an entity is called, reads as and looks like (`DashboardEntityPresenter`, with the frontend's rules per kind of entity in `Entity/`, `Cover/`, `Media/`…). Every renderer shares it, so it imports no UI framework, no design system and not `Shared`: a lint rule (`dashboard_runtime_has_no_ui`) and a test (`RuntimeBoundaryTests`) fail when it does. It answers in terms a renderer finishes: a colour is `DashboardEntityColor` (theme variable names, a light's own colour, a fallback), a picture is `Data`, a change of states is made inside `states.transaction`, an action that acts calls `feedback`. Anything a second renderer would need (a rule about an entity, a name shared with the server, what an action asks of the host) goes here, not in a renderer. What it needs from an app is handed to its `DashboardContext`: the words (`DashboardStrings`), an entity's icon (`DashboardEntityDescriber`), how the server and its user want things written (`DashboardWording`), and the server through closures. A string is a property of `DashboardStrings` with an English default, filled from `L10n` in the app. Its tests are in the package (`Tests/`).
- **`HADashboardUIKit`** (in `Sources/HADashboardRenderers`, linked into `Shared-iOS` and re-exported, with the runtime) is the iOS renderer: it maps a parsed card and the live state of its entity onto a design-system component (`DashboardCardView` is the one switch from card type to view), decides what a card with no model becomes, gives each card type its default size in a section's grid (`Layout/`), and works for any parsed dashboard. It compiles without the app: it cannot import `Shared`, so it has no `L10n`, no `Current` and no feature types. Where the runtime meets SwiftUI is `DashboardContext.connectRenderer()` (the animation of a change of states, the haptics) and `DashboardEntityPresenter+Color` (the runtime's colour terms read against the design system's theme); whoever makes a `DashboardContext` to draw with these views calls `connectRenderer()` once. Its tests are in `Tests/Dashboards` and run with `fastlane test_dashboards`.
- **`Sources/App/Frontend/Dashboard`** is the app's side of the renderer: `DashboardStrings+App` and `DashboardEntityDescriber+App` hand over the app's translations and its icons, `DashboardServerClient` answers what cards ask of the server, `DashboardServerConnection` carries the subscriptions.
- **`Sources/App/Frontend/NativeHome`** is the App Labs "Native Home" feature: the app's own pages in place of the web frontend. **While it is on there is no web view at all**: `HomeAssistantViewModel` makes none (`ensureWebViewController` refuses), retires the one there was, and reports a `NativeHomeFrontend` to the app coordinator in its place, so links, notifications and shortcuts land on the app's pages. A page the app draws (the home dashboard, the user's own dashboards) is shown; anything else is never handed to a web view: a tab shows `NativeHomeUnavailablePageView`, and a tap, a link or a menu entry that leads there says so in the "Not available natively yet" alert, by name (`NativeHomeRouter.present(unsupported:)` / `present(unavailable:)`, `DashboardActionRequest.unavailable`). Do not add a web fallback for something that is missing: name it in the alert. What only presents over "the frontend" or refreshes it (the camera player, the "Add to" screens, a link that opens a screen of the app's) takes an `AppOverlayPresenter` and reaches it through `Current.sceneManager.withFrontend`, which hands over the web view or the app's own pages, whichever is on screen; `webViewControllerPromise` is only for what needs the web view itself, and never resolves while the native home is on. A camera's details are the app's full-screen `CameraPlayerView`. It always comes with the native tab bar (`AppLabsFeature.isNativeTabBarActive`), whose tabs are its pages (`NativeHomePage`), with what they present hosted once over the tabs (`NativeHomeChrome`).

**What draws lives here, not in the kit.** HADashboardKit reads dashboards and keeps them up to date; the renderers are the local package `Sources/HADashboardRenderers`, one library for each kind of screen. A card, a page or a component is changed there, in the same pull request as the app; only a new card type's model, or a rule every renderer shares, goes to the kit. The libraries still know nothing of the app: they cannot import `Shared`, and what they need is handed to them. Their tests are in the project's own bundles, since the project's schemes run no test target of a local package (they skip it without a word).

- **`HADashboardPanelsKit`** (linked into `Shared-iOS`) draws the built-in pages beside the dashboards: calendar, to-do lists, energy, history, logbook, map and most settings pages. A host conforms to `DashboardPanelsHost`; `DashboardPanelsPreviewHost` is one with fixtures and no server, for previews and tests. Its tests are in `Tests/Dashboards` and run with `fastlane test_dashboards`.
- **`HADashboardWatchKit`** (linked into `WatchApp`) is the watchOS renderer. Its tests are in `Tests/WatchAppTests/Dashboard` and run with `fastlane test_watch`.

### Which version of the kits

The Xcode project pins `HADashboardKit` and `HADesignSystemKit` to a commit (`kind = revision`), because several branches and two apps move them at different times. The other kits stay on versions.

- Pin only a commit that is on the kit's `main` and whose CI has finished. `main` is never force-pushed: a pinned commit has to stay there.
- A branch moves its own pin, in the change that needs it.
- **Check the design system when you move `HADashboardKit`.** Its `Package.swift` asks for a version of `HADesignSystemKit`, and a commit pinned here overrides that without a word: a design system that is too old resolves, and only fails to compile or draws wrong. The pinned commit has to contain the tag it asks for.
- A breaking change to `HADashboardKit` or `HADashboardRuntimeKit` has every renderer to build: `HADashboardUIKit` for iOS and `HADashboardTVKit` for tvOS, whose files are empty on iOS. A third, `HADashboardWatchKit`, is only built for watchOS.

### The Apple TV app

`TVApp` has the iPhone app's bundle identifier, so the App Store treats the two as one app. It shows the native dashboards and nothing else: there is no web view on tvOS.

- **`Shared-tvOS`** is a framework whose module is called `Shared`, like `Shared-iOS` and `Shared-watchOS`, but it is small. `Sources/TVShared` declares tvOS versions of what the iOS files it compiles expect (`Current`, `Server`, `AppIntentServerAPI`), and the target adds single files from `Sources/Shared` that need nothing else (`L10n`, `DashboardServerCommand`, the domain rules). That is what lets the dashboards' App Intents and their words (`Sources/App/Frontend/Dashboard`, `Sources/Extensions/AppIntents/Dashboard`) compile for both platforms as they are. To use another shared file on tvOS, add it to the target's membership in the project file. Do not copy it, and do not add the rest of `Shared` with it.
- **`HADashboardTVKit`** (in `Sources/HADashboardRenderers`, linked into `Shared-tvOS` and re-exported) is the tvOS renderer, over the same `HADashboardRuntimeKit` as the iOS one. Everything is drawn for focus: a card with one entity is a tile, selecting it does what a tap on its icon does in the browser (`Domain.actsWhenSelected`), and holding Select opens the entity's details, where every control is a round button, a stepper or a menu (`TVEntityControls`). Custom cards are left out unless `tvShowsCustomCards` asks for their placeholder. It imports neither `Shared` nor a design system: colours come from the server's theme through `ThemeEngine`.
- **A camera on the TV** (`Sources/TVApp/Camera`) plays over WebRTC, or over HLS where the server offers no WebRTC or it fails. The iPhone app's WebRTC package has no tvOS version, so `TVApp` links LiveKit's build of it (`LiveKitWebRTC`, types prefixed `LKRTC`), and `TVCameraPeer` is the counterpart of `WebRTCClient`.
- **The Top Shelf** (`Sources/TVTopShelf`) lists the home's areas, the one the TV is in first. The extension only reads what the app last wrote (`Sources/TVApp/TopShelf`) to the app group's `Library/Caches`, the one place tvOS lets an app write to in a shared container, so it needs neither the session nor the network. An item opens the app with `homeassistant://navigate/home/areas-<id>` (`TVLink`).
- **A client certificate (mTLS)** is copied from the iPhone app with the sign-in, when the person agrees: the phone sends the file it keeps for the Apple Watch (`ClientCertificateManager.transferMaterial`), and the TV keeps it with HAAuthKit's `HAKeychainClientCertificateStore`. Everything the TV asks of the server over HTTP goes through `Server.http` (`ServerHTTP`), which shows the certificate to that server's addresses only. The system's video player cannot use one, so a camera with HLS alone shows pictures there.
- **CI tests the TV app** in the `test-tvos` job (`fastlane test_tvos`), with the tests of `HADevicePairing` and `HADashboardTVKit`. A file `TVApp` or `Shared-tvOS` shares is listed in the project's exceptions for them, and must not import anything without a tvOS version, `HADashboardUIKit` among them.
- **`HADevicePairing`** (local package, linked by both apps) is the sign-in. The TV listens on the local network and shows a QR code (`PairingOffer`, a link to `home-assistant.io/get-mobile-app` with the offer after the `#`, so that the system camera opens the app, or the App Store without it) with its address and a one-time public key. The phone logs in on the server's own page, then sends the authorization code encrypted with that key (`PairingSender`); the TV exchanges it for its own tokens (`ServerSignIn`). The phone's tokens are never shared. An offer that leads outside the local network is refused.

## Apple Watch Sign-In

The watch has sessions of its own, one for each server. It never uses the iPhone's for a server it gets now.

- **Signing in** is the Apple TV's flow over another link, since watchOS lets no app listen on the network: the watch shows a QR code (`WatchPairingOffer`), the phone logs in on the server's page and sends the encrypted authorization code as the `watchSignIn` message, and the watch exchanges it (`WatchServerSignIn`). One code does for every server. watchOS has no Core Image, so `QRMatrix` makes the code.
- **A watch that does not answer** is asleep, more often than not: the wrist goes down during the login. The phone asks to keep it awake and sends the login again for a minute, then offers to try again with the same one (`AppleWatchAuthorization`). The code works once, so the watch signs in once with each and repeats its answer (`WatchPairingAnswers`).
- **Whose token it is** is a setting of the server (`ServerTokenOwner`), stored with the token in one step. `ServerInfo.restored(over:)` decides what a sync from the iPhone may change: never a session of the watch's own. A server the watch did not have comes without a session (`withoutSession`).
- **`WatchSignInState`** is what follows from that: `own`, `iPhone` (a watch from before, not migrated yet), `ended` (deleted in Home Assistant) and `signedOut`. The watch sends it in its `WatchContext`; `AppleWatchSignInStore` keeps it on the phone.
- **A watch from before keeps working** with the iPhone's session until the person signs in, and is reminded (`SignInReminder`: daily on the watch, weekly on the iPhone). Do not remove the shared session, or stop sending tokens to the watch, before that migration is given an end.
- The simulators cannot carry WatchConnectivity messages between an iPhone and a watch (`appconduitd` is missing), so the flow needs real devices, or a stand-in for `WCSessionProtocol`.

## Cameras on the Apple Watch

A camera is an item of the watch's home like any other (`Domain.watchDisplayOnly`). Its screen is the picture every entity with one gets (`WatchEntityScreenBuilder.picture()`), marked `isLive`, and the watch app plays the camera's stream over it (`Sources/WatchApp/Home/Camera`, `WatchCameraLiveView`, handed to `WatchEntityScreenView` as `live`). The picture is what shows until the stream has its first frame, and a tap switches between the stream covering the screen and showing whole. The camera's screen has no refresh button, and the Digital Crown sets the volume of its sound (`WatchCameraVolumeControl`, the system's control).

- **The same cascade as the phone**: `CameraStreamPlan` and `CameraPlayerPlayback` live in `Sources/Shared/Common/Camera` and decide the players and their order on every platform. A player the platform cannot run is left out of the plan (`CameraPlayerType.supportedOnThisPlatform`).
- **WebRTC cannot run on watchOS**, so the watch plays HLS and then the camera's pictures. The media goes over UDP sockets and the signaling over the server's WebSocket, and watchOS refuses both to an app that is not in a call or playing audio (TN3135); no WebRTC build has a watchOS slice either. The simulator allows such connections, so it proves nothing about them.
- **There is no `camera/capabilities` on the watch** (a WebSocket command). `stream_camera` over the webhook, which the HLS player sends anyway, says whether the camera has an HLS stream.
- **A server behind a client certificate or a security exception plays over HLS too.** watchOS has no `AVAssetResourceLoader` to fetch the stream for the player as the phone does (`CameraHLSAssetLoader`), and the player never presents the certificate itself (a default credential in `URLCredentialStorage` does not reach it either). So the watch reads the playlist and downloads each segment with its own requests, and plays each one, after the initialization section, as a file of its own in an `AVQueuePlayer` (`WatchCameraHLSPlaylist`, `WatchCameraDownloadedHLSPlayer`). A growing fragmented file with `AVFragmentedAssetMinder` was tried and stops at the first segment.
- **Streams and pictures do not go through the iPhone** (`ServerRequestPerformer.perform(allowsRelay: false)`): megabytes every few seconds are not what WatchConnectivity carries.
- **Pictures instead of the MJPEG proxy**: where the phone falls back to `camera_proxy_stream`, the watch asks for `camera_proxy` with the width and height it draws, twice a second (`WatchCameraStream.fetchPicture`, `WatchCameraPicturesPlayerModel`). The proxy sends the same pictures at the camera's full size, 250 KB to 1 MB each, and a real watch got one every one to three seconds.
- **When nothing plays**, `WatchCameraStreamErrorView` is the error state of the iPhone's camera notification (`NotificationErrorViewController`), in its words, with what each method said behind "Show details" (`WatchCameraStream.failureDetails`).

Cards never call the server: they hand a `DashboardActionRequest` to the `DashboardContext`, so the whole tree renders from `DashboardPreviewFixtures` in a preview.

Inside the feature, `NativeHomeViewModel` only puts pieces together, and each piece has one job: `NativeHomeLoader` asks the server, `NativeHomeServerData` holds what it answered (and builds the strategies' snapshot from it), `NativeHomeRouter` knows where the user is and what is presented (the stack, the sheets, the alerts) and decides where a tap or a link leads, `NativeHomeFrontend` stands where the web frontend would for the app coordinator, `DashboardServerClient` answers what cards ask of the server (history, logbook, forecasts, pictures, toggles and actions), and `NativeHomeCache` keeps a copy for the next launch.

**Every request to the server is an App Intent.** The loader and the server client build no request themselves: each read or action is a hidden intent of its own under `Sources/Extensions/AppIntents/Dashboard` (`GetAreaRegistryAppIntent`, `GetDashboardConfigurationAppIntent`, `GetEntityHistoryAppIntent`, `ToggleDashboardEntityAppIntent`, `PerformDashboardActionAppIntent`…), which conforms to `DashboardServerAppIntent`, sets `isDiscoverable = false`, and sends through `AppIntentServerAPI` in Shared (`reply(to:on:data:)` for a `DashboardServerCommand`, `performAction`, `picture`). A read hands the server's reply back as JSON text. A new request is a new intent there (reuse an existing one when it does the same job), added to the App target's membership of the `Extensions` folder in the project file; check `Metadata.appintents/extract.actionsdata` of the built app to confirm it is hidden. Subscriptions are the exception, because an intent ends and a subscription does not: they go through `NativeHomeConnection`, named by `DashboardServerSubscription` and `NativeHomeServerEvent`.

The names of domains, actions and device classes (`Domain`, `Service`, `DeviceClass`), and the pure part of the climate model (`ClimateControlState`, `ClimateHvacMode`), are declared in the `HAModels` package so that packages can use them; what the app knows about each (icons, localized names, what a tap does) stays in `Shared` as extensions.

**The frontend is the reference, at a named version.** The strategies, the entity display rules and the card components are ports, each with the frontend file it follows named in its README or doc comment. Check a change against the frontend's source at the release the port was last reconciled with, and against the page itself on a simulator: the same view with Native Home off and on, side by side. The frontend walks entities in the order the server holds their states, so the app reads that order (`GetEntityOrderAppIntent`) rather than sorting.

**Fixed vocabularies are enums with tests, never lists of string literals**: commands, subscriptions, events, system data keys, config flow sources (`ConfigFlowDiscoverySource`) and the like each have a `String` enum, and a test under `Tests/App/NativeHome` pins the raw values to what the server sends. Views reach navigation through `viewModel.router` and the frontend through `viewModel.frontend`; a change to the router is republished by the view model, so a view that watches the view model sees it. New behaviour goes in the piece that owns that job, not in the view model.

## The "World" Pattern (Dependency Injection)

This project uses the **"World" pattern** for dependency injection, inspired by [Point-Free's "How to Control the World"](https://www.pointfree.co/blog/posts/21-how-to-control-the-world). This is the most important architectural concept in the codebase.

### How It Works

A single global `Current` variable of type `AppEnvironment` holds all dependencies as mutable properties:

```swift
// Sources/Shared/Environment/Environment.swift
public var Current: AppEnvironment { ... }

public class AppEnvironment {
    public var date: () -> Date = Date.init
    public var calendar: () -> Calendar = { Calendar.autoupdatingCurrent }
    public var servers: ServerManager = ServerManagerImpl()
    public var clientEventStore: ClientEventStoreProtocol = ClientEventStore()
    // ... many more dependencies
}
```

### Usage in Production Code

Access dependencies through `Current`:

```swift
let now = Current.date()
let server = Current.servers.all.first
Current.Log.info("Something happened")
```

### Usage in Tests

Override dependencies for testing:

```swift
Current.date = { Date(timeIntervalSince1970: 1000000) }
Current.servers = FakeServerManager()
```

### ⚠️ Critical Rule

**Never assign to `Current.*` properties outside of test code.** This is enforced by a custom SwiftLint rule that will fail CI. In production code, only _read_ from `Current`.

### Beta-Only Features

`Current.isTestFlight` is the only supported way to limit a feature to beta builds — no bespoke flags, build settings, or `#if` branches. Every gate must be paired with a draft PR that removes it; see the `ha-ios-workflow-ci` skill for the procedure.

## Existing Installs and Older Servers

**Ask what happens on the first launch after updating.** Code that detects state on launch, a stored ID, a store's format, a keychain or app group identifier, an entitlement, or a string's format arguments all meet data the previous version wrote. An install that already has registrations must not be treated as new, and an ID that App Intents, Spotlight or widgets saved must keep resolving. Write the upgrade behavior into the PR description.

**Check what the server accepts before sending a new field.** Read the `mobile_app` webhook schema in Home Assistant core for the field, find the first core version that accepts it, and send it only to servers at that version or later (`server.info.version`). The schema can differ by entity type: `binary_sensor` rejects `state_class`.

**IDs built from server data must stay unique and stable.** When the server sends no `uid`, combine enough fields that two items never collide, and keep the same ID for the same item across refreshes.

## Additional Resources

- [Home Assistant contributor docs (Apple)](https://contributors.home-assistant.io/companion/apple/)
- [Contributing Guidelines](../../../CONTRIBUTING.md)
- [Point-Free: How to Control the World](https://www.pointfree.co/blog/posts/21-how-to-control-the-world)
