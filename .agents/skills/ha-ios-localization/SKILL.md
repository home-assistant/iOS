---
name: ha-ios-localization
description: Localization via SwiftGen-generated L10n accessors and the en.lproj .strings files, and reusing the Home Assistant frontend's own strings. Use when adding or changing user-facing strings, building a native version of something the frontend shows, working with the L10n/CoreStrings/FrontendStrings tables, or dealing with Lokalise-managed translations.
---

# Localization

## How Strings Work

If the text also exists in the Home Assistant frontend, stop here and follow [Strings the Frontend Already Has](#strings-the-frontend-already-has) instead. The steps below are for text only the app has.

1. **Add strings** to the English `.strings` file: `Sources/App/Resources/en.lproj/Localizable.strings`
2. **SwiftGen auto-generates** type-safe accessors in `Sources/Shared/Resources/Swiftgen/Strings.swift` when building the app
3. **Use generated accessors** via the `L10n` enum:

```swift
// In Localizable.strings:
"settings.title" = "Settings";
"sensor.name_%@" = "Sensor: %@";

// In Swift code (auto-generated):
let title = L10n.Settings.title
let name = L10n.Sensor.name("Temperature")
```

There are multiple string tables:
- `Localizable.strings` → `L10n` enum
- `Core.strings` → `CoreStrings` enum
- `Frontend.strings` → `FrontendStrings` enum

The watch app has its own `Localizable.strings` and `Frontend.strings` in `Sources/WatchApp/Resources`, with only the strings its code uses, because the app's files are too large for it. They are cut out of the app's files, translations included, and are not in Lokalise: never edit them by hand. Add every string to the app's file, and run `python3 Tools/watch_strings.py` when code the watch builds, shared code included, starts using it. CI fails when one is missing. The script's `NOT_SHOWN` lists shared code whose strings the watch never shows: take a file out of it before the watch starts to show them.

All string lookup flows through `Current.localized.string` which handles locale fallback.

> **Important**: Translations for other languages are managed externally via [Lokalise](https://app.lokalise.com/public/834452985a05254348aee2.46389241/). Only add/modify strings in the `en.lproj` files.

## Strings the Frontend Already Has

**When the app shows something the frontend also shows, use the frontend's string. Never add a copy of it to `Localizable.strings`.** The frontend's text is already translated. A copy starts in English in every language, has to be translated again, drifts from the frontend when it is reworded, and adds its size to the app 34 times.

1. **Look for the text** in [`src/translations/en.json`](https://github.com/home-assistant/frontend/blob/dev/src/translations/en.json) of `home-assistant/frontend` before adding any string to a native version of a frontend screen, card or dialog.
2. **Pick the key of the same place, not just the same English.** Words like "Name" or "Open" have many keys, and their translations differ by context. Find the key the frontend component itself uses. Prefer it over a similar one from another page.
3. **Use its accessor if the app has it.** In Lokalise and `Frontend.strings` the levels are joined with `::`, so `ui.common.save` is `ui::common::save`, and its accessor is `FrontendStrings.uiCommonSave`.
4. **If the app does not have it yet, get it linked.** Only keys with the iOS platform in the frontend's Lokalise project are downloaded. A maintainer adds it with the "Lokalise: Add iOS to Frontend Keys" workflow, which takes the keys separated by commas, and then runs "Download Localized Strings". List the keys you need for them. Do not edit `Frontend.strings` by hand, since the download overwrites it, and do not add a temporary copy to `Localizable.strings`.

- **Placeholders and plurals arrive as raw text**, for example `{documentation_link}` or `{count, plural, one {device} other {devices}}`, and the generated accessor takes no arguments. Fill them in with `FrontendStrings.format(FrontendStrings.uiExample, ["count": count])`, which uses the plural rules of the user's language. The names are those of the English text.
- **The app takes the frontend's translations as they are.** A translation with a placeholder the English lacks gives way to the English, and one that leaves a placeholder out is shown without it.
- **Add an `L10n` string only for text the frontend does not have**, such as what is specific to the app or the device. Do not reword a frontend string only to make it different.
- **App Intents are the exception**: what Shortcuts shows needs its key in `Localizable.strings` (see the `ha-ios-app-intents` skill).
- Packages take their text from the app, so pass them the `FrontendStrings` value.

## Changing a String

- **Give the string a new key when you change its meaning or its format arguments.** The daily Lokalise PR rewrites existing keys with what Lokalise holds, so an English string edited in place gets reverted, and its snapshots fail. Changing `%@` arguments under the same key breaks every translation's format.
- **Error messages, alerts and watch or Assist text shown to the user are user-facing**, and go through `L10n` like any label.
- **Re-read the copy next to behavior you change.** A setting's footer, an alert or an explanation that described the old behavior is now wrong.
- Delete strings your change leaves unused.
