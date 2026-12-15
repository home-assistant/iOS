---
name: ha-ios-app-intents
description: Rules for the App Intents, entities and queries people see in the Shortcuts app. Use when adding, changing, renaming, hiding, deprecating or removing an `AppIntent`, `AppEntity`, `AppEnum` or `EntityQuery`, adopting `EnumerableEntityQuery`, `EntityPropertyQuery` or `IndexedEntity`, writing an intent's title, description or parameter copy, or listing App Intent changes in a PR description.
---

# App Intents in Shortcuts

People build shortcuts and automations on the app's actions and keep them for years. An App Intent they can pick in the Shortcuts app is public API: its copy has to make sense to someone who has never seen the code, and it cannot change or disappear under a shortcut that uses it.

## What shows up in Shortcuts

- **Every `AppIntent`**, unless it sets `isDiscoverable = false` (the widget and control configuration intents do). An intent behind an App Shortcut can show as a tile rather than a row in the action list; it is just as public.
- **A "Find \<type name\>" action per listable entity type.** Shortcuts adds one on its own when an entity's query adopts `EnumerableEntityQuery` or `EntityPropertyQuery`. A schema entity (`@AppEntity(schema:)`) that is also an `IndexedEntity` gets one too in builds made with Xcode 27.3. No code declares these actions, so it is easy to add one without noticing.
- **Type and parameter names.** An entity's or enum's `typeDisplayRepresentation` is what the Find action, the pickers and the variables are called.

## See what a change shows

Do not reason about this from the code alone. After touching an intent, an entity or a query:

1. Build and run the app in a simulator, then open `shortcuts://create-shortcut`, tap **Edit** and pick the app in the action list. Search for "Find" as well.
2. Shortcuts can keep showing the previous build's actions for a while. Relaunch the app and Shortcuts before trusting what the list says.
3. Compare with a build of `main`: nothing may appear, disappear or be renamed that the change does not intend.

The built app's `Metadata.appintents/extract.actionsdata` is the same information as JSON (`actions` with `isDiscoverable` and `title`, `entities` with `displayTypeName`), which makes the comparison with `main` easy to script.

## Copy: user friendly and localized

Everything Shortcuts displays follows both rules:

- the intent's `title` and `description`
- each `@Parameter` title and description, and each `@Property` title
- `typeDisplayRepresentation` and `caseDisplayRepresentations` of entities and enums
- `findIntentDescription` of a listable query
- dialogs and error messages the intent returns

**Localized** means a key with an English default, and the same key in `Sources/App/Resources/en.lproj/Localizable.strings` so Lokalise picks it up:

```swift
static let title: LocalizedStringResource = .init(
    "app_intents.reload_widgets.title",
    defaultValue: "Reload widgets"
)
```

A bare literal such as `TypeDisplayRepresentation(name: "Scene")` is not localized. When you change existing copy, the `ha-ios-localization` skill says when it needs a new key.

**User friendly** means:

- Say what the action does and what each parameter expects, in words a Home Assistant user would use.
- No Swift type names. A schema entity is named after its type unless told otherwise ("Find CalendarEventSchemaEntity"). If it is only there for Siri, set `static let isAssistantOnly = true` on it. Only schema types have that switch: conforming another entity to `AssistantSchemaEntity` by hand fails the build.
- No duplicates. Two actions with the same name, or two that do the same job, are one too many. Entity type names must be distinct, because each becomes a Find action's name.
- Every action has to be useful on its own in a shortcut. If it only exists for a widget, a control or Siri, hide it instead of listing it.

## Changing or removing an action that shipped

Once an action has been in a release, a saved shortcut may depend on it. Do not:

- delete the intent or rename its type
- rename, remove or retype a parameter, or make an optional one required
- rename or delete an entity or enum type that a parameter uses, or an enum case

Any of these breaks existing shortcuts without telling the user.

To retire an action, deprecate it and keep it working. Shortcuts then tells people what to use instead:

```swift
struct OldThingAppIntent: AppIntent, DeprecatedAppIntent {
    static var deprecation: IntentDeprecation<NewThingAppIntent> {
        .init(
            message: .init("app_intents.old_thing.deprecation", defaultValue: "Use New thing instead."),
            replacedBy: NewThingAppIntent.self
        )
    }
}
```

- An incompatible change to parameters is a new intent plus a deprecation of the old one, not an edit in place.
- Delete a deprecated intent only in a later release, in a PR of its own.
- `isDiscoverable = false` is not a way to retire a shipped action. It hides the intent from Shortcuts, Spotlight and Siri alike.
- **A Find action cannot be deprecated.** It disappears the moment its query stops being listable, and every shortcut that used it breaks. Treat adopting `EnumerableEntityQuery` or `EntityPropertyQuery` as adding a user-facing action you will have to keep: decide it on purpose, name the entity type well and give the query a `findIntentDescription`.

## In the PR description

A PR that adds, updates or removes anything listed under [What shows up in Shortcuts](#what-shows-up-in-shortcuts) says so in its description, by the name people see in Shortcuts:

- **Added**: new actions, including Find actions the change causes
- **Updated**: renamed or reworded actions, changed parameters, renamed entity or enum types
- **Removed or deprecated**: what goes away, and what replaces it

These changes are user-facing, so they also need the documentation PR described in the `ha-ios-workflow-ci` skill.
