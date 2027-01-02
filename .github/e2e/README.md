# End-to-end tests

The [`E2E` workflow](../workflows/e2e.yml) runs `Tests/UI/OnboardingE2ETests.swift` against a real
Home Assistant every night at 05:00 UTC, mirroring [home-assistant/android][android-workflow]'s own
`e2e` workflow. The flow onboards the app from the welcome screen, then drives the frontend into
opening the app's **native** settings screen, which is what proves the external message bus works
end to end. An hour later it runs `Tests/UI/RestoredDeviceE2ETests.swift`, in a job of its own
because every flow onboards from scratch on an erased simulator, and an hour after that
`Tests/UI/MTLSOnboardingE2ETests.swift`, the same onboarding through a proxy that requires a client
certificate (see [mTLS](#mtls) below), and at 08:00 `Tests/UI/ServerAlertsE2ETests.swift`, the security
alerts (see [Security alerts](#security-alerts) below). Every Monday at 04:00 it also runs
`Tests/UI/WidgetsE2ETests.swift`, every widget and control the app offers (see [Widgets](#widgets) below).
A manual run picks the flow through the `test` input.

## The fixture

`homeassistant/` is a Home Assistant configuration directory with its `.storage` pre-seeded, so an
instance started against it comes up already onboarded, with a fixed administrator account:

| Username | Password   |
| -------- | ---------- |
| `citest` | `h7jk99&U` |

It is a copy of the fixture in [home-assistant/android][android-fixture], minus the `go2rtc` config
entry, which needs a binary the container ships and a `pip`-installed core does not. Keeping the two
in step means both apps are tested against the same instance, with the same entities and credentials.

## Running it locally

Start an instance. Use a copy: Home Assistant rewrites `.storage` and writes its database and logs
into whichever config dir it is given. The interpreter has to satisfy core's `requires-python`,
which is 3.14.2 or newer; `pip` refuses the install and names the version it wanted if it is older,
so there is no need to check the patch level up front.

```bash
cp -R .github/e2e/homeassistant /tmp/homeassistant && python3.14 -m venv /tmp/ha && /tmp/ha/bin/pip install homeassistant && /tmp/ha/bin/hass --config /tmp/homeassistant
```

Then run the flow. The lane checks the instance first, walking the same login exchange the app
performs during onboarding, and erases the simulator so the app starts at the welcome screen:

```bash
bundle exec fastlane e2e
```

It takes `url:`, `username:`, `password:` and `device:` options, all defaulting to the fixture above
and an `iPhone 17`, and `test:` to pick which test runs, defaulting to `OnboardingE2ETests`. Each
test onboards from the welcome screen, so only one runs per erased simulator.
`Tests/UI/RestoredDeviceE2ETests.swift` onboards, relaunches the app with
`-E2E_VENDOR_IDENTIFIER` set to another device's identifier, which is what a backup restored onto new
hardware looks like to the app, and sets the device up as a new one from the screen that follows:

```bash
bundle exec fastlane e2e test:RestoredDeviceE2ETests
```

`Tests/UI/RestoredDeviceFlowsRecordingTests.swift` holds the same flows paced for watching, one per test
and each picking up where the one before left off, for recordings rather than the nightly:
`Tools/record_ui_test.sh` runs one of them with `test-without-building`, exports the screen recording XCTest
keeps in the result bundle, and re-encodes it at 30 fps. The device names it relaunches as are unique per
run through `TEST_RUNNER_E2E_RUN_ID`, so a simulator that already ran them can run them again.

```bash
xcodebuild build-for-testing -project HomeAssistant.xcodeproj -scheme Tests-UI -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath build/DerivedData
export TEST_RUNNER_E2E_RUN_ID=$(date +%H%M)
Tools/record_ui_test.sh "$UDID" Tests-UI/RestoredDeviceFlowsRecordingTests/test1Onboards onboarding.mp4
Tools/record_ui_test.sh "$UDID" Tests-UI/RestoredDeviceFlowsRecordingTests/test2SetsUpAsANewDevice new-device.mp4
```

The two-server flow (`test6SetsUpTwoServersAsANewDevice`) adds a second server first, so it needs a second
instance at `E2E_HOME_ASSISTANT_SECOND_URL` (default `http://localhost:8124`) that Home Assistant tells apart
from the first: a copy of the fixture with another `uuid` in `.storage/core.uuid`, its own `location_name` in
`.storage/core.config`, and `server_port` set to 8124 in the `stable` entry of `.storage/http`. Setting the
port in `configuration.yaml` instead makes it a pending HTTP config, which Home Assistant reverts five minutes
later unless confirmed from its UI, and the instance then fails to restart on the port the first one holds.

To check the instance without running the flow:

```bash
python3 Tools/home_assistant_e2e_auth.py --url http://localhost:8123 --username citest --password 'h7jk99&U' --timeout 300 --require-component mobile_app
```

## mTLS

`Tests/UI/MTLSOnboardingE2ETests.swift` onboards through an nginx reverse proxy with
`ssl_verify_client on`, so even the first request fails without a client certificate. That covers
the places the app presents one: the probe that notices the requirement and asks for the certificate,
the login web view, the registration request and the WebSocket behind the frontend. It is the
counterpart of `.maestro/onboarding-mtls.yaml` in home-assistant/android, with the pieces that were
Android-specific swapped for their simulator equivalents:

| | Android | iOS |
| --- | --- | --- |
| Proxy | `nginx:stable-alpine` container | `nginx` from Homebrew, started by `mtls/proxy.sh` |
| Trusting the run's CA | debug-only trust anchor compiled into the APK | `xcrun simctl keychain <udid> add-root-cert`, done by the lane after erasing |
| Getting the `.p12` into the app | the system certificate installer, driven by Maestro | `-E2E_CLIENT_CERTIFICATE_FILE`, a launch argument onboarding honours only in the fastlane-snapshot configuration, in place of the file picker |

The file picker is the one step not driven: it runs in another process and exposes nothing to
XCUITest. Everything after it, the password prompt included, is the real flow.

`mtls/generate-certs.sh <out-dir>` writes a one-day CA, the server certificate for `localhost`, the
client certificate and its `client.p12` (password `e2ep12pass`, name `e2eclient`); nothing with a
private key is committed. `mtls/proxy.sh start <out-dir> [<upstream>]` renders
`mtls/nginx.conf.template` and starts nginx on port 8443 in front of the instance, keeping its pid
file and logs in that directory; `proxy.sh stop <out-dir>` stops it.

Locally, with an instance on port 8123 and `brew install nginx`:

```bash
.github/e2e/mtls/generate-certs.sh /tmp/mtls
.github/e2e/mtls/proxy.sh start /tmp/mtls
bundle exec fastlane e2e test:MTLSOnboardingE2ETests url:https://localhost:8443 mtls_certificates:/tmp/mtls
.github/e2e/mtls/proxy.sh stop /tmp/mtls
```

The `mtls_certificates:` option is what makes the lane trust the CA on the simulator, hand the
`client.p12` to the flow, and verify the instance through the proxy, since the check script
presents `client.pem` when given `--ca-certificate`, `--client-certificate` and `--client-key`.
Without the client certificate the proxy must answer 400; with it the instance answers through it.
Not every `curl` reports the 400: the one on the CI runner exits 35 as soon as the proxy asks for a
client certificate it does not have, which is why the workflow runs the first check through Python:

```bash
python3 -c 'import ssl,urllib.request,urllib.error;c=ssl.create_default_context(cafile="/tmp/mtls/ca.pem")
try: urllib.request.urlopen("https://localhost:8443/api/",context=c)
except urllib.error.HTTPError as e: print(e.code)'
curl -s --cacert /tmp/mtls/ca.pem --cert /tmp/mtls/client.pem --key /tmp/mtls/client.key https://localhost:8443/api/
```

The iOS Simulator shares the host's network stack, so `http://localhost:8123` is also the address to
type into onboarding by hand on a simulator running on the same machine. This is the one place iOS
has it easier than Android, whose emulators need an egress tunnel and a DNS override to reach the
same instance.

## Security alerts

`Tests/UI/ServerAlertsE2ETests.swift` covers the alerts the app reads from
`https://alerts.home-assistant.io/mobile.json`: after onboarding, a cold launch shows an alert that
applies to the server's Core version as a toast and posts it as a notification once, the toast's
link opens, a second launch shows it again until it is swiped away and a third does not, and Settings
lists the alert, badged with the server, with its entry above the servers.

The test does not read the published feed, whose alerts come and go and apply to whichever Core
versions were affected. It builds its own, dated the day before, and hands it to the app as a `data:`
URL through `-E2E_ALERTS_URL`, a launch argument only the fastlane-snapshot configuration honours:
one admin-only alert for every Core since 2020.1, which the fixture's administrator always matches,
and one for Core 2020.1 and older, which must never show.

```bash
bundle exec fastlane e2e test:ServerAlertsE2ETests
```

## Widgets

`Tests/UI/WidgetsE2ETests.swift` uses every widget the way a person does: each test adds one from the
gallery, sets it up in its editor, and taps it wherever it can be tapped. That covers the widgets of the
Home Screen and of the Lock Screen, the custom widgets built in the app, and the controls of Control
Center. A tap that runs something is checked against the entity's state on the server, and a tap that
opens the app against what the app then shows.

```bash
bundle exec fastlane e2e test:WidgetsE2ETests
```

What the widgets show and control is defined at the end of `homeassistant/configuration.yaml`: a light,
a switch, a fan and a cover that keep whatever state they are given, a script and an automation that
count their runs, a scene, a button, a sensor and a camera, and a dashboard (`e2e_plan.yaml`, with its
pictures in `www/`) whose picture elements card has an icon for three of them. The rest is set up by the flow itself through
Home Assistant's API, before the app first connects: a local calendar and its events, the to-do items,
and an energy dashboard fed with imported statistics. `Tests/UI/E2EHomeAssistantAPI.swift` is that API,
and `Tests/UI/E2ESpringboard.swift` drives the gallery, the editors, the Lock Screen and Control Center.

Unlike the other flows, its tests share one onboarded simulator, each starting by removing what the one
before left behind, so a widget that fails does not keep the others from being checked.

A widget runs in the app's extension, which is not launched with the app's arguments. The flow passes
`-E2E_SHARE_CONFIGURATION YES` to have the app store its configuration where the extension reads it.
Without it the extension takes the build for a debug one and refreshes the server's token as a client the
token was never issued to, which the server refuses for good.

## Keeping the fixture in sync

Nothing enforces that this stays level with Android's copy, so when they regenerate theirs it drifts
silently. To compare:

```bash
for f in $(cd .github/e2e/homeassistant/.storage && ls); do curl -fsS "https://raw.githubusercontent.com/home-assistant/android/main/.github/e2e/homeassistant/.storage/$f" | diff -q - ".github/e2e/homeassistant/.storage/$f" || echo "differs: $f"; done
```

`core.config_entries` is expected to differ: the `go2rtc` entry is deliberately removed here.

## When a run fails

A failing nightly opens an issue titled "E2E: the nightly `<test>` is failing", one per flow ("weekly"
for the widgets), labelled `automated`, naming the step that failed and linking the run. Later failures are added to
that same issue as comments, and a closed one is reopened, so a bad week leaves one thread to read
rather than seven issues. Only the scheduled run reports: a manual dispatch is usually someone working on the
workflow itself. GitHub's own notification for a failing schedule reaches only whoever last edited
the cron line, which is why this exists.


The `e2e-artifacts` artifact carries a screen recording of the run under `e2e-recording/`, which is
usually the quickest way to see where the flow went wrong. Alongside it are Home Assistant's own log,
the `/api/config` it reported, the full `.xcresult` and, for the mTLS flow, nginx's access and error
logs.

Recordings are kept for passing runs as well, through `uiTestingScreenshotsLifetime` in
[`Tests-UI.xctestplan`](../../Tests/UI/Tests-UI.xctestplan); Xcode would otherwise discard them on
success. That is what the test plan exists for. It costs roughly 160 MB per run, so the artifact is
kept for 14 days rather than the 90-day default.

The widgets flow is the exception: it records over an hour, so it runs with
[`Tests-UI-Widgets.xctestplan`](../../Tests/UI/Tests-UI-Widgets.xctestplan), which only keeps the
recordings of the tests that fail.

## Notes

- The test is not repeatable on a simulator that has already onboarded: it starts from the welcome
  screen, and the location and notification prompts it answers only appear once. Erase the device
  between runs, which is why the lane never retries a failure.
- The elements it drives are identified by `AccessibilityIdentifier`, which is compiled into both
  the app and the UI test bundle, so a rename breaks the build rather than the nightly run. Only the
  frontend's own elements are matched on their copy, since the app does not own those.

[android-workflow]: https://github.com/home-assistant/android/blob/main/.github/workflows/e2e.yml
[android-fixture]: https://github.com/home-assistant/android/tree/main/.github/e2e/homeassistant
