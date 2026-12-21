Home Assistant for Apple Platforms
=================

[![TestFlight Beta invite](https://img.shields.io/badge/TestFlight-Beta-blue.svg)](https://www.home-assistant.io/ios/beta/)
[![Download on the App Store](https://img.shields.io/itunes/v/1099568401.svg)](https://itunes.apple.com/app/home-assistant-open-source-home-automation/id1099568401)
[![GitHub issues](https://img.shields.io/github/issues/home-assistant/iOS.svg?style=flat)](https://github.com/home-assistant/iOS/issues)
[![License Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-green.svg?style=flat)](https://github.com/home-assistant/iOS/blob/master/LICENSE)

## Getting Started

Home Assistant uses Bundler, Homebrew, and SPM to manage build dependencies. You'll need Xcode 27.0 (or later), currently a beta, which you can download from [Apple Developer Downloads](https://developer.apple.com/download/). You can get the app running using the following commands:

```bash
git clone https://github.com/home-assistant/iOS.git
cd iOS

# Install the Ruby tooling (Fastlane) using one of the following.
# Swift Package Manager dependencies are resolved automatically by Xcode.

## install ruby via homebrew, use that
brew install ruby@$(cut -d. -f1-2 .ruby-version)
$(brew --prefix)/opt/ruby@$(cut -d. -f1-2 .ruby-version)/bin/bundle install

## install ruby via rbenv, use that
brew install rbenv ruby-build
rbenv install
bundle install

## install ruby via mise, use that
brew install mise
mise install
bundle install
```

Once this completes, you can launch  `HomeAssistant.xcodeproj` and run the `App-Debug` scheme onto your simulator or iOS device.

## Native audio (proposed)

The iOS app advertises `nativeAudio: { version: 1, queue: true, remote_control: true }` through the external
app configuration and injects `window.companionAudio` into the Home Assistant page and
its frames. In the matching frontend, the single local target is called “This device”;
the Companion preference selects browser or native audio. No browser audio APIs or
third-party players are intercepted.

The implementation lives in `Sources/App/Frontend/NativeAudio`. The matching TypeScript
contract and client live in `src/external_app/native_audio.ts` in the frontend repository.
This capability is not advertised on Mac Catalyst.

### Queue handoff

- A queue entry has a unique `id`, a `title`, optional `artist`/`album`, and an optional `resource`.
  Repeated occurrences of the same song need distinct queue-entry IDs.
- A resource contains an absolute HTTP(S) `url`, `mime_type` and optional `expires_at`
  (Unix seconds). These are in-memory playback inputs, not persistent credentials.
- Queue replacement supports `start_id` and `autoplay`. Append, remove, reorder and resource
  updates require a `session_id` and `expected_revision`; stale mutations fail without
  changing the queue. Reordering preserves the current entry.
- Removing the current entry selects its next surviving successor; if none exists, the
  current entry becomes empty rather than replaying an earlier song.
- The logical queue is separate from the preparation window: the player prepares only
  the current and next entry, not 1,000 AVPlayer items for a 1,000-entry queue.
- Resources may be provided lazily. A missing or expired current resource produces
  `resource_required` rather than silently skipping the entry. Native playback cannot
  assume suspended webpage JavaScript will resolve resources in the background.
- Playback state is separate from queue contents. State events use a process-wide monotonic
  `sequence`; queue revisions change only when queue contents or resources change.

Playback, track advancement and system media controls run natively while the webpage is
suspended. The queue lives in the app process, not in durable storage. Disposing a webpage
client does not stop playback; use the explicit `stop` command.
Native playback preserves a recording-capable audio session's category. If the session is
record-only, playback reports `audio_session_in_use` instead of switching its category.

### Webpage and iframe API

The public API is available to configured Home Assistant pages and their embedded HTTPS
frames, without application-specific domains or adapters. A third-party origin receives
a native permission prompt on its first queue handoff, and again when taking over another
origin's playback. Permissions are scoped to the current top-level page. After reloading,
a caller may invoke `authorize` to reconnect to its existing queue without replacing it.
An unapproved caller's `state` request returns idle without showing a prompt.

```javascript
const audio = window.companionAudio;
if (!audio) throw new Error("Native audio is unavailable");
await audio.request("capabilities", {});
const unsubscribe = audio.subscribe((state) => console.log(state));
const state = await audio.request("queue/replace", {
  items: [{
    id: "entry-1",
    title: "Track",
    resource: {
      url: new URL("/media/track.mp3", location.href).href,
      mime_type: "audio/mpeg"
    }
  }],
  autoplay: true
});
await audio.request("pause", { session_id: state.session_id });
unsubscribe();
```

Commands include `capabilities`, `authorize`, `state`, `queue/get`, `queue/replace`,
`queue/append`, `queue/remove`, `queue/reorder`, `queue/resource`, `select`, `pause`,
`resume`, `stop`, `next`, `previous`, `seek` and `volume`. Requests reject with a safe
`code` and `message`. State and queue-read responses contain metadata, not media URLs.
State events include a monotonic `sequence`; queue edits use `expected_revision`.
Only the owning origin may control its session.

### Optional Home Assistant server control

The Companion setting “Allow Home Assistant Playback Control” is off by default.
When enabled together with “Prefer Native Player,” the app connects to a Core version
with the proposed `mobile_app` native audio channel, including while the player is idle.
An unsupported server fails explicitly; local playback continues.
Turning the setting off revokes server control without stopping local playback.
After a WebSocket reconnect, the current page retries the channel only while both settings
remain enabled and its native session is still the owner.
Server control is available only while the Companion app remains connected; a suspended,
terminated or offline app cannot be woken by this connection.

Permission covers this server, owning origin and current native session only. Replacing
the local queue, removing the server, or re-registering the device revokes it.
Resources and credentials are never included in state reports. Control uses the existing
authenticated, TLS-aware HAKit connection, not webpage JavaScript or the notification channel.
If playback remains buffering for 30 seconds, the player reports `playback_timeout` rather
than leaving the device indefinitely in a buffering state.

Core exposes an opt-in `media_player` on the registered device. Control uses standard
`media_player` services, including play/pause, stop, next, previous, seek, volume and
`play_media` for audio URLs and Home Assistant Media Source items. New media replaces the
current item; stopping leaves the authorized player available for a later selection.
These services complete only after native execution is acknowledged. Browsing media
stored on the iPhone is not implemented. The Companion-specific WebSocket channel below
carries commands and state between Core and the authorized app; local queue mutations
remain available to the owning webpage through the native bridge.

The version 2 WebSocket API consists of `mobile_app/native_audio_channel` (subscription
with webhook ID, native session ID and version), `mobile_app/native_audio_state`, and
`mobile_app/native_audio_result`. Publication requires the registration's owner and the
exact subscribed socket/channel ID. Commands include a unique ID, session, expected
revision and a 10-second expiration. The app serializes execution, rejects expired or
stale requests, and does not execute a duplicate command twice.
For Home Assistant media, Core can send a signed `server_path` instead of an absolute URL.
The app resolves it against the current connection to that server; unrelated external media
continues to use its original URL without Home Assistant credentials. Core retains absolute
URLs for version 1 clients.

State is reported on meaningful changes and approximately every five seconds while the
app can execute. Core expires availability after 30 seconds. Background audio can keep
the app reachable; paused, suspended, terminated or offline apps cannot be reliably
woken through this connection. Timeouts mean execution is unconfirmed, not successful.

### Media compatibility

- Public HTTP(S) audio uses AVFoundation directly, including public audio HLS/live streams
  when supported by the device.
- Home Assistant audio uses the app's existing server connection when both the caller
  and resource belong to that server.
- Same-origin third-party audio can use a native snapshot of applicable WebView cookies
  and the client identity previously used for that exact origin. These values stay native.
- Authenticated resources currently require progressive audio with a known positive
  length and consistent HTTP byte ranges. Protected HLS and unknown-length protected
  streams fail explicitly. Authenticated redirects are not followed.
- Cross-origin authenticated media, arbitrary JavaScript request headers, WebKit-specific
  trust decisions and custom website authentication are not automatically transferable.
  Supply a directly playable resource instead; errors do not silently fall back to browser playback.
- Cookie state is captured on queue replacement. Updating a resource URL does not refresh
  that snapshot; replace the queue when its page-session context changes.

Device testing uses a separate, locally signed project. Signing workarounds and disabled
test-build capabilities are not part of this feature.

## Testing just the frontend

To just test the [frontend](https://github.com/home-assistant/frontend), you can use a simulator version built by our GitHub actions.

1. Install Xcode from the [App Store](https://developer.apple.com/download/) making sure it's at least the version noted above. You do not need to install or run anything else.
2. Launch the simulator at `/Applications/Xcode.app/Contents/Developer/Applications/Simulator.app` or in Xcode under the Xcode menu > Open Developer Tool.
3. Open a simulator under File > Open Simulator. You can install older versions of iOS in Xcode's Components preferences.
4. Download a simulator build from the [the GitHub action](https://github.com/home-assistant/iOS/actions/workflows/ci.yml?query=branch%3Amaster) under "Artifacts."
5. Drag the result `.app` on drop it on top of the simulator.
6. Locate the app on the home screen and click it to launch.

The simulator behaves different than you might expect:

| Action | Effect |
| -- | -- |
| Click | Tap |
| Click & drag | Scroll |
| Hold ⌥ | Add a second touch point |
| Hold ⇧⌥ | Move both touch points |
| ⌘←, ⌘→ | Rotate |
| ⌘S | Take screenshot |
| ⌘R | Record video |
| ⌘K | Toggle software keyboard |

You can now debug the WebView in this simulator build using Safari's Web Inspector:

1. Make sure "Show Develop menu in menu bar" is enabled in Safari's Advanced preferences.
2. Under the Develop menu, expand the "Simulator" menu for the simulator you've opened.
3. Choose the WebView you want to inspect. A new window will open.

## Code Signing

Although the app is set up to use Automatic provisioning for Debug builds, you'll need to customize a few of the options. This is because the app makes heavy use of entitlements that require code signing, even for simulator builds.

Edit the file `Configuration/HomeAssistant.overrides.xcconfig` (which will not exist by default and is ignored by git) and add the following:

```bash
DEVELOPMENT_TEAM = YourTeamID
BUNDLE_ID_PREFIX = some.bundle.prefix
```

Xcode should generate provisioning profiles in your Team ID and our configuration will disable features your team doesn't have like Critical Alerts. You can find your Team ID on Apple's [developer portal](https://developer.apple.com/account); it looks something like `ABCDEFG123`.

## Code style

Linters run as part of Pull Request checks. Additionally, some linting requirements can be autocorrected.

```bash
# checks for linting problems, doesn't fix
bundle exec fastlane lint
# checks for linting problems and fixes them
bundle exec fastlane autocorrect
```

To run `autocorrect` automatically before each commit, install the git pre-commit hook once:

```bash
bundle exec fastlane install_git_hooks
```

In the Xcode project, the autocorrectable linters will not modify your source code but will provide warnings. This project uses several linters:

- [SwiftFormat](https://github.com/nicklockwood/SwiftFormat)
- [SwiftLint](https://github.com/realm/swiftlint) (for things SwiftFormat doesn't automate)
- [Rubocop](https://rubocop.org) (largely for Fastlane)
- [YamlLint](https://yamllint.readthedocs.io/en/stable/index.html) (largely for GitHub Actions)

## Continuous Integration

We use [Github Actions](https://github.com/home-assistant/iOS/actions) alongside [Fastlane](https://fastlane.tools/) to perform continuous integration both by unit testing and deploying to [App Store Connect](https://appstoreconnect.apple.com). Mac Developer ID builds are available as an artifact on every build of master.

### Environment variables

Fastlane scripts read from the environment or `.env` file for configuration like team IDs. See [`.env.sample`](https://github.com/home-assistant/iOS/blob/master/.env.sample) for available values.

### Deployment

Although all the deployment is done through Github Actions, you can do it manually through [Fastlane](https://github.com/home-assistant/iOS/blob/master/fastlane/README.md):

### Deployment to App Store Connect

```bash
# creates the builds and uploads to the app store
# each save their artifacts to build/
bundle exec fastlane mac build
bundle exec fastlane ios build
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md)

## LICENSE

Apache-2.0

## Credits

The format and some content of this README.md comes from the [SwipeIt](https://github.com/ivanbruel/SwipeIt) project.

[![Home Assistant - A project from the Open Home Foundation](https://www.openhomefoundation.org/badges/home-assistant.png)](https://www.openhomefoundation.org/)
