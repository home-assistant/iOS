# Siri evaluations

`Tests/UI/SiriEvaluations` scripts requests to Siri with Apple's
[Siri Evaluations](https://developer.apple.com/documentation/sirievaluations) framework and grades
which of the app's intents Siri calls, with which values, and which entities it finds. It is how a
change to an intent's title, description, parameters or App Shortcut phrases gets measured instead of
tried by hand.

Nothing here runs in CI. Siri evaluations need a physical device, and the frameworks ship with
Xcode 27.3 or newer, so every file is wrapped in `#if canImport(SiriEvaluations)` and compiles to
nothing on an older Xcode.

## What is covered

| Test | Scenarios | Passes when |
| ---- | --------- | ----------- |
| `entityControlByApp` | Requests to switch, dim, set a temperature, open and close, worded "Use Home Assistant to…" | every call matches and Siri's reply names the entity |
| `entityControl` | The same requests worded "In Home Assistant, …" | every call matches and Siri's reply names the entity |
| `homeTools` | Activating a scene, running a script, triggering an automation, locking a lock, taking a camera snapshot, reading a to-do list, showing an entity's details | every call matches |
| `appTools` | Tools beyond devices: updating sensors, opening the app's settings, reloading widgets, opening a page, adding an entity to the Apple Watch, asking Assist | every call matches |
| `entityState` | Questions about an entity, and "show", which must not change anything | every call matches and Siri's reply names the entity |
| `shortcutPhrases` | The read-only App Shortcut phrases, word for word, under each name the app answers to | every call matches and Siri's reply names the entity |
| `reminders` | Adding to a to-do list, a follow-up answer, marking an item done | every call matches |
| `calendars` | Creating an event, with and without naming the calendar | every call matches |
| `phrasingVariations` | Indirect, clipped and incomplete wording of the requests above | 70% of the calls match |

Every scenario starts from the Home Screen, so Siri cannot answer from whatever the app happens to
show. `shortcutPhrases` is the floor: if a phrase the app registers does not reach its intent, no
other wording will. The next four are the requests that must always work. `phrasingVariations` is the set to grow: add
the wording people actually use, watch the score, and raise the bar as it improves. Siri's answers
vary between runs, so run a set more than once before trusting a change in its score.

## How a request is worded

Siri reaches the app's tools reliably when the request names the app as what does the job: "Use Home
Assistant to turn on the kitchen lights", "Close the garage with Home Assistant", "What is the state
of the blinds in Home Assistant". A request that only opens with the app's name, "In Home Assistant,
turn on the kitchen lights", is answered by Siri's own home control, which replies that it found no
such device. `entityControlByApp` and `entityControl` hold the same six requests in the two wordings
so the difference stays measured; expect the second to fail until Siri changes.

## Requirements

- Xcode 27.3 or newer.
- A physical device on iOS 27.3 or newer that supports Apple Intelligence, with Siri set up, Developer
  Mode on and Settings > Developer > Enable UI Automation on.
- The debug app installed on it, signed by the same team as the `Tests-UI` runner.

## Use a dedicated device

An evaluation speaks each request to the real Siri, and Siri hands it to whatever on the device can
handle it. Naming the app in the request does not confine it to the app under test: "turn on the
kitchen lights" is answered by Apple Home when the device has accessories, and a reminder or a
calendar event goes to any other Home Assistant build installed, or to Reminders and Calendar. The
suite only observes the debug app, so those actions happen without showing up in the report.

Run the suite only on a device where all of these hold:

- No Apple Home accessories. Home is shared through iCloud, so a device signed in to a personal
  Apple Account controls that person's home; sign in with a test account, or turn Home off under
  iCloud.
- No other Home Assistant build installed: no App Store, TestFlight or beta app.
- The debug app's only server is the evaluation home below. Servers survive a reinstall, so check
  the list on a device that has had the debug app before.
- The device is not signed in to a personal Apple Account. When Siri does not pick the app, a
  reminder or an event is created in Reminders or Calendar and syncs through iCloud, and a question
  about a list can be answered by reading a note from Notes. `reminders`, `calendars` and
  `phrasingVariations` have all done this.
- Siri's language is one the scenarios are written in; see [Languages](#languages).

The first run on a new device should be `entityState` alone, which only asks questions. Read Siri's
replies in the report: if any of them names a real device, stop.

The first time Siri wants to use a newly installed build it asks for consent, in words like "From now
on, I can help you with requests like this in Home Assistant. OK?". Until someone agrees on the
device, every call shows up as planned but stopped for the user's answer. The `consent` test asks a
read-only question and answers yes; run it once, alone, before the other sets, and only on a device
whose owner agreed to that.

## The evaluation home

The scenarios talk to a fictional home. Before each one the suite stops unless the debug app has
exactly one server configured and every entity it offers belongs to one named **Siri Evaluations**.
That check covers the debug app only; it is no substitute for the dedicated device above.

`Tests/UI/SiriEvaluationsHome` builds that server. It is the [E2E fixture](../../.github/e2e/README.md)
with Home Assistant's demo integration on top, listening on port 8124 so it can run next to an E2E
instance, under a location name and an instance id of its own. Create a config directory, which
copies the fixture and gives it a fresh id:

```bash
python3 Tests/UI/SiriEvaluationsHome/home.py prepare ~/siri-evaluations-home
```

Start it, with Home Assistant installed the way the E2E README describes:

```bash
hass --config ~/siri-evaluations-home
```

Then name and place its devices. Run this with the interpreter Home Assistant is installed in, since
it needs `aiohttp`, and with the fixture's password from the E2E README. It is safe to run again, and
it stops before changing anything if the server it reached is not named Siri Evaluations:

```bash
python3 Tests/UI/SiriEvaluationsHome/home.py provision --password '<fixture password>'
```

It ends by checking the entities the scenarios name:

| Name | Entity | Area |
| ---- | ------ | ---- |
| Kitchen Lights | `light.kitchen_lights` | Kitchen |
| Bed Light | `light.bed_light`, dimmable | Bedroom |
| Living Room Thermostat | `climate.living_room_thermostat` | Living Room |
| Living Room Blinds | `cover.living_room_blinds` | Living Room |
| Garage Door | `cover.garage_door` | Garage |
| Shopping List | `todo.shopping_list` | none needed |
| Family | `calendar.family` | none needed |
| Movie Night | `scene.movie_night`, turns the bed light off | Living Room |
| Good Night | `script.good_night`, switches `input_boolean.good_night_ran` on | Bedroom |
| Vacation Mode | `automation.vacation_mode`, switches `input_boolean.vacation_mode_ran` on | none needed |
| Side Door | `lock.side_door`, a template lock over `input_boolean.side_door_locked` | Entrance |

The last four come from `configuration.yaml`, since the demo integration has no scene, script,
automation or lock; each leaves a trace on the server that shows whether it really ran. Each sits in an area because the app only offers entities that sit in a room. A few more demo
devices are placed too (Ceiling Lights, Office Lights, Entrance Lights, Kitchen Window), so that
"kitchen" and "lights" each match more than one thing, the way they do in a real home. The names
live in `SiriEvaluationHome.swift` and in `home.py`; change them in both.

Two scenarios use what the server already has, under the name it comes with: the camera snapshot
asks for the demo integration's "Demo camera", and opening a page asks for the Energy page.

On the device, remove any other server from the debug app and onboard it to this one. It announces
itself on the local network as Siri Evaluations, and is reachable at `http://<this Mac's address>:8124`.
Stop the instance when the run is over.

## Languages

The scenarios are written in English and Brazilian Portuguese. Siri hears a request in one language,
and the App Shortcut phrases it matches against are the ones localized for that language, so the
requests, the entity names and Siri's language have to agree. For a device whose Siri speaks
Portuguese, name the home's entities in Portuguese (the entity ids stay the same):

```bash
python3 Tests/UI/SiriEvaluationsHome/home.py provision --password '<fixture password>' --language pt-BR
```

Relaunch the debug app so it picks up the new names, and run with
`TEST_RUNNER_SIRI_EVALUATIONS_LANGUAGE=pt-BR` next to `TEST_RUNNER_SIRI_EVALUATIONS=1`. Without it
the suite speaks English. Each request sits next to its translation in `SiriEvaluationLanguage.say`,
and a new language is a case in `SiriEvaluationLanguage.swift` plus a table in `home.py`.

## Running

Connect and unlock the device, then:

```bash
TEST_RUNNER_SIRI_EVALUATIONS=1 xcodebuild test -project HomeAssistant.xcodeproj -scheme Tests-UI -destination 'platform=iOS,name=<device name>' -only-testing:Tests-UI/SiriEvaluationTests
```

To run one set, name its test: `-only-testing:'Tests-UI/SiriEvaluationTests/entityState()'`.

Without `SIRI_EVALUATIONS=1` in the runner's environment the suite is skipped, so running the whole
`Tests-UI` scheme never hands the device to Siri by accident. From Xcode, add the variable to the
test plan's environment and run `SiriEvaluationTests`. `SIRI_EVALUATIONS_BUNDLE_ID` points the suite
at a build other than `io.robbie.HomeAssistant.dev`.

## Reading the results

Open the Report navigator, select the test run and then **Evaluations**. Each scenario shows what
Siri did next to what was expected. A failed check is usually one of three things:

- Siri passed the wrong value: revise that parameter's title and description.
- Siri planned the call but did not run it: the row says why, usually a question or a confirmation.
  Add a turn that answers it if that is the conversation worth testing.
- Siri never called the intent: its reply at the end of the turn says what it did instead.

Siri only calls intents the app marks as tools (`ToolIntent`), and it fills an entity parameter from
what it can find: the Spotlight index first. An intent that is planned with an entity of another type
than its parameter points at that gap rather than at the wording.

A scenario that could not run at all shows its error instead of metrics and does not count toward
the averages, so read the report as well as the score.

## Adding a scenario

Add a `SiriScenario` to the matching file, or a new `*Scenarios.swift` with its own test in
`SiriEvaluationTests.swift`. Intents and entities are looked up by type name in
`SiriEvaluationApp.swift`, except an intent migrated from a custom intent, which is looked up by its
`intentClassName` (`OpenPageIntent`, not `OpenPageAppIntent`); under the wrong name the report says
"not called" even when Siri ran it. An expectation names a parameter by its property name. Where an intent must
not run, say so with `Calls(.disallowed)`: a question that switches a light is worse than a question
that goes unanswered.
