# HAEntityDisplay

How an entity reads, exactly as the Home Assistant frontend writes it: its state and attributes in
words, and numbers, dates, times and durations in the user's format.

The frontend does this in the browser, from the user's profile, the server's configuration, the
entity registry and the translations of integrations. This package is a port of that code, so a
native view says `15.6 °C`, `Detected` or `Open · 70%` where the web dashboard does.

It has no UI and knows nothing about the app: no `Current`, no `L10n`, no HAKit, no SwiftUI. Its
only dependency is Foundation, and nothing in it assumes what the text is for.

```swift
let formatter = EntityDisplayFormatter(
    locale: FrontendLocale(userData: userData, fallbackLanguage: "en"),   // frontend/get_user_data, key "language"
    config: ServerConfiguration(timeZone: "Europe/Amsterdam", unitSystem: ServerUnitSystem(units: units)),
    localization: FrontendLocalization(backend: { translations[$0] }),    // frontend/get_translations
    entities: { registry[$0] }                                            // config/entity_registry/list_for_display
)

let entity = DisplayEntity(entityId: "cover.garage", state: "open", attributes: ["current_position": 70])

formatter.stateDisplay(entity)                               // "Open"
formatter.attributeValueDisplay(entity, attribute: "current_position")   // "70%"
formatter.stateContentText(entity)                           // "Open · 70%", what a tile shows
formatter.stateContent(entity)                               // the same as pieces, some of which tick
```

## What goes in

- `FrontendLocale`: the frontend's `FrontendLocaleData`, the user's language and their number,
  time, date, time zone and first weekday preferences. Each preference is a `String` enum whose raw
  values are what the server stores. A value this package does not know becomes `.unknown`, which
  takes the branch the frontend's code takes for a value it has no case for (documented on each
  enum).
- `ServerConfiguration`: what is read from `hass.config`, which is the time zone and the unit
  system.
- `EntityRegistryDisplayEntry`: the display precision, translation key and platform of an entity,
  through a closure from entity id to entry.
- `DisplayEntity`: an entity as plain values, with its attributes as `JSONSerialization` produces
  them.
- `FrontendLocalization`: the frontend's `hass.localize` in two halves. `backend` looks up the keys
  of the server's translations (`component.binary_sensor.entity_component.motion.state.on`;
  `BackendTranslationKey` builds every key that is asked for, all in the categories `entity` and
  `entity_component`). `frontend` translates the few strings that are the frontend's own
  (`FrontendStringKey`), each of which has its English text built in.
- `HostEnvironment`: what the frontend reads from the browser, which is its locale (for the `system`
  formats), its time zone (for `local` times) and the clock. It defaults to the device, and a test
  or a widget timeline can fix all three.

## What comes out

- `stateDisplay` / `stateParts`: the state in words, or as value, spacing and unit.
- `attributeValueDisplay` / `attributeValueParts` / `attributeNameDisplay`: the same for an
  attribute, and the attribute's name.
- `stateContent`: what a tile, badge or row says about an entity, the rules of the frontend's
  `state-display` element as an ordered list of `StateContentPiece`. Most pieces are text. A moment
  in time (`.timestamp`) and the time left on a timer (`.timerRemaining`) carry their values, because
  the frontend renders them as elements that rewrite themselves every second. `text(for:)` gives
  the text of a piece as of `host.now()`, `changesOverTime` says whether it is worth asking again,
  and `stateContentText` is all of it joined with ` · `.
- The formatters underneath are public too: `NumberFormatting`, `DateFormatting`, `TimeFormatting`,
  `DateTimeFormatting`, `DurationFormatting`, `RelativeTimeFormatting`.

The rules of `state-display`, in short:

- Without a configured content a domain shows its default: `state` and `current_temperature` for
  climate, `state` and `current_position` for cover and valve, `percentage` for fan, `state` and
  `current_humidity` for humidifier, `brightness` for light, `remaining_time` for timer,
  `install_status` for update, and `state` for everything else.
- An attribute the entity does not have is left out. So are a cover's or valve's
  `current_position`, a fan's `percentage` and a light's `brightness` when they are 0, whatever
  the state: a closed cover reads `Closed`, not `Closed · 0%`. When nothing is left, the state is
  shown.
- The state of a domain whose state is a moment (button, scene, event, datetime and the rest of
  `EntityDomain.timestampState`) and of a sensor with device class `timestamp` is a relative time
  with a capital first letter (`5 minutes ago`, `Yesterday`); a sensor with device class `uptime`
  reads as how long it has been (`2 hours`). `StateDisplay` alone writes those states as a full
  date and time: the relative time is the element's doing.
- `last_changed`, `last_updated`, `last_triggered`, an input datetime's `timestamp`, a calendar's
  `start_time` and `end_time` and the sun's `next_…` attributes are relative times too, and a
  timer's `finishes_at` is a date and time.

## What is in it

The Swift is kept close to the TypeScript so the two can be read side by side: the same function
names, the same parameter order, the same comments where the frontend explains itself. Every
function takes one parameter the TypeScript has no need for, the `HostEnvironment`.

| Here | Frontend (`src/`) |
|------|-------------------|
| `EntityDisplayFormatter` | `common/translations/entity-state.ts` (`computeFormatFunctions`) |
| `Entity/StateDisplay` | `common/entity/compute_state_display.ts` |
| `Entity/AttributeDisplay` | `common/entity/compute_attribute_display.ts` |
| `Entity/ValueParts` | `common/entity/value_parts.ts` |
| `Entity/EntityAttributeTables` | `data/entity/entity_attributes.ts` (the three tables the display reads) |
| `Entity/WeatherUnit` | `data/weather.ts` (`getWeatherUnit`) |
| `Entity/GroupMembers` | `data/group.ts` (`computeGroupMemberIds`, `computeGroupMemberEntries`) |
| `Entity/UpdateDisplay` | `data/update.ts` (`computeUpdateStateDisplay`), `common/entity/supports-feature.ts` |
| `Entity/BackendTranslationKey` | the key templates of the two `compute_…_display.ts` files |
| `StateContent/StateContent` | `state-display/state-display.ts` |
| `StateContent/TimestampDisplay` | `panels/lovelace/components/hui-timestamp-display.ts` (what it writes) |
| `StateContent/TimerDisplay`, `StateContentTimer` | `data/timer.ts` (`timerTimeRemaining`, `computeDisplayTimer`), `state-display/ha-timer-remaining-time.ts` |
| `Numbers/NumberFormatting` | `common/number/format_number.ts` |
| `Numbers/NumberRounding` | `common/number/round.ts` |
| `Numbers/UnitSpacing` | `common/translations/blank_before_percent.ts`, `blank_before_unit.ts` |
| `DateTime/DateFormatting` | `common/datetime/format_date.ts` |
| `DateTime/TimeFormatting` | `common/datetime/format_time.ts`, `use_am_pm.ts` |
| `DateTime/DateTimeFormatting` | `common/datetime/format_date_time.ts` |
| `DateTime/DurationFormatting`, `DurationData` | `common/datetime/format_duration.ts`, `components/ha-duration-input.ts` (`HaDurationData`) |
| `DateTime/DurationConversion` | `common/datetime/seconds_to_duration.ts`, `duration_to_seconds.ts` |
| `DateTime/RelativeTimeFormatting` | `common/datetime/relative_time.ts` |
| `DateTime/RelativeTimeUnitSelector`, `RelativeTimeDifference`, `RelativeTimeThresholds` | `common/util/select-unit.ts` |
| `DateTime/FirstWeekdayResolution` | `common/datetime/first_weekday.ts` |
| `DateTime/TimeZoneResolution` | `common/datetime/resolve-time-zone.ts` |
| `Inputs/FrontendLocale` and its five enums | `data/translation.ts` |
| `Vocabulary/EntityDomain` | `common/const.ts` (`TIMESTAMP_STATE_DOMAINS`), `compute_state_display.ts` (`NUMERICAL_DOMAINS`, `DATE_TIME_DOMAINS`) |
| `Vocabulary/SensorNumericDeviceClass`, `SensorTimestampDeviceClass` | `data/sensor_entity_constants.ts`, `data/sensor.ts` |
| `Vocabulary/FrontendStringKey` | `translations/en.json` |
| `Support/DateStringPattern` | `common/string/is_date.ts`, `is_timestamp.ts` |
| `Support/String+CapitalizeFirstLetter` | `common/string/capitalize-first-letter.ts` |

A few types stand in for the browser rather than for the frontend:

| Here | Browser |
|------|---------|
| `Numbers/IntlNumberFormat` | `Intl.NumberFormat`, on Foundation's number format styles |
| `DateTime/IntlDateTimeFormat` | `Intl.DateTimeFormat`, on `DateFormatter` templates |
| `DateTime/IntlRelativeTimeFormat` | `Intl.RelativeTimeFormat` and `Intl.NumberFormat` with `style: "unit"`, on `RelativeDateTimeFormatter` and `DateComponentsFormatter` |
| `DateTime/IntlDurationFormat`, `UnitListPattern` | `Intl.DurationFormat` and `Intl.ListFormat` with `type: "unit"`, on `Duration.UnitsFormatStyle` |

and `Support/JSNumber`, `JSValue` and `JSDate` are JavaScript's `Number(…)`, `parseFloat`,
`String(…)`, `Math.round`, truthiness, `JSON.stringify` and `new Date(string)`, because the
frontend's logic leans on what those answer (`Number("")` is 0, `"48.0"` keeps its zero, a `null`
step is an integer).

Fixed vocabularies (domains, device classes, attribute names that are table keys, units, content
names, the frontend's own translation keys) are `String` enums under `Vocabulary/` and `Inputs/`,
each with a test that pins its raw values. What entities bring (states, other attribute names,
units of measurement) stays a string.

Reconciled against `home-assistant/frontend` release `20261125.6`.

## How close it is to the browser

Browsers and Foundation format with the same library and data (ICU and CLDR), so the work is in
asking the same question. Four things browsers do around ICU are repeated here:

- A narrow no-break space (U+202F) or thin space in a date or time becomes a plain space, so a
  time reads `9:15 PM` with U+0020. Numbers keep what ICU gives them: French groups thousands with
  U+202F, Swedish has a real minus sign (U+2212), and English a hyphen-minus.
- The hour of a time has the number of digits that was asked for, not the number in the locale's
  pattern. That is why a 24 hour time reads `09:05` in English and `9:05` in German or British
  English, and `09:05:00` in all of them.
- The hour cycle is forced on the pattern, so a locale that counts 0 to 11 still shows 12 on a 12
  hour clock.
- Numbers round halves away from zero (`1.005` is `1.01`).

The output was compared with WebKit's (`jsc`, the engine of the app's web view, on macOS 27.3) for
all 65 languages the frontend ships: 26 date and time formats on two dates, the 12 or 24 hour probe
of `use_am_pm.ts`, 15,015 relative times, 8,190 unit formats and 12,090 durations (long, narrow,
digital and the three "always show" variants, including negative ones and ones no clock would
show). All of them were identical.

### Known differences

- **Other browsers, other data.** The text follows the ICU data of the operating system, as
  WebKit's does. A browser that ships its own ICU (Chrome, Firefox, and Node, which runs the
  frontend's tests) can join or abbreviate differently where the data differs. The one case of the
  frontend's tests that this touches: `formatShortDateTimeWithSeconds` is `Nov 18, 11:12:13 PM` in
  Node and `Nov 18 at 11:12:13 PM` with the system's data. Others seen: Dutch `a.m.` against `AM`,
  German `Samstag 9:12 AM` against `Samstag, 9:12 AM`. The test keeps the frontend's expectation as
  a known issue.
- **Where the browser throws.** The frontend does not catch every `RangeError`, and a card then
  fails to render. Here the entity still reads: a display precision outside 0 to 100 shows the
  state as it is, a `media_duration` with a fraction of a second shows as a plain number, and a
  server time zone Foundation does not know is replaced by the device's.
- **Objects as attribute values.** They are shown as JSON with their keys sorted. The frontend
  keeps the order the server sent, which a Swift dictionary no longer has.
- **Date strings.** `JSDate` reads the ISO forms of the JavaScript specification
  (`2020-01-01`, `2020-01-01T12:00:00+00:00`, with a blank for the `T`). Browsers also accept
  looser strings (`January 1, 2020`), which read as invalid here, and each is lenient in its own
  way about impossible dates such as February 30, which are invalid here.
- **Languages without data.** `Intl` falls back to the browser's own language for a language it
  has no data for. Foundation formats with ICU's root data instead.
- **An unknown `date_format`.** The frontend has no branch for it and prints `undefined`. Here it
  formats like `language`.
- **An empty translation of a frontend string.** `FrontendLocalization.string` uses the English
  text when the caller's translation is empty, where `hass.localize` would return the empty string.
- **Right-to-left durations.** WebKit wraps a piece of a duration that contains left-to-right text
  in directional isolates (U+2068, U+2069). Here that is decided by a simple test (a Latin letter,
  or the left-to-right mark before a minus sign), which matched for Arabic, Persian, Hebrew and
  Urdu but is not ICU's own algorithm.
- **The `system` formats.** They follow `HostEnvironment.locale`, by default `Locale.current`,
  which includes the device's 24 hour switch. How far a web view's default locale follows the same
  settings was not verified.

## What is left out

Everything the listed files reach is ported, except what only exists for the browser:

- The Lit elements themselves: `state-display`, `hui-timestamp-display` (its interval, its tooltip
  and the `timestamp-tooltip` option) and `ha-timer-remaining-time` with its controller. Their
  rules are here; when to redraw is the renderer's business.
- `formatEntityName` and with it `common/entity/compute_entity_name_display.ts`, which needs the
  device, area and floor registries. The `device_name`, `area_name`, `floor_name` and
  `parent_device_name` contents ask the `entityName` closure of `EntityDisplayFormatter` instead.
- The memoization of formatters (`memoizeOne`, the `Intl.NumberFormat` cache). Formatters and
  patterns are cached inside the `Intl…` types.
- The fallbacks for browsers without `Intl.DurationFormat`, and in `resolve-time-zone.ts` the check
  of the browser's time zone against a list (`__haNativeTimeZone`, `@vvo/tzdb`), which works
  around a polyfill.
- `isNumericState`, which is `isNumericFromAttributes` of an entity's attributes.
- The parts of the data files nothing here reads: `NON_NUMERIC_ATTRIBUTES` and
  `STATE_CONDITION_HIDDEN_ATTRIBUTES`, the unit tables of `sensor_entity_constants.ts`, the other
  constants of `const.ts`, and the websocket calls and editing helpers of `update.ts`, `timer.ts`,
  `weather.ts`, `group.ts`, `sensor.ts` and `translation.ts`.
- The date helpers no display path reaches: `absolute_time.ts`, `calc_date.ts`,
  `calc_date_range.ts`, `check_time.ts`, `localize_date.ts`, `create_duration_data.ts`,
  `milliseconds_to_duration.ts`, `normalize_duration.ts`, `weekday.ts`, `sort_weekdays.ts`,
  `value_to_date.ts`.

## Building

```bash
cd Sources/HAEntityDisplay
swift build
swift test
```

The tests are the frontend's own (`test/common/entity`, `test/common/datetime`,
`test/common/string`, `test/data/timer.test.ts`), ported case by case and run as an English browser
in UTC like the frontend runs them, plus the rules of `state-display`, which the frontend does not
test, and entities as a live dashboard has them.

`EntityDisplaySnapshotTests` writes a table of fixture entities (`Tests/DisplayFixtures.swift`), in
English, in German and with 24-hour times and decimal commas, into `Tests/__Snapshots__`. No-break
spaces show as `⍽` there. After a deliberate change, re-record them with
`SNAPSHOT_TESTING_RECORD=all swift test` and review the diff.

`Examples/HAEntityDisplayDemo` is an app to type an entity and see how it reads. See its README.
