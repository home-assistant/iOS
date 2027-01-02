# HADashboardPanelsKit

The pages a Home Assistant server offers beside its dashboards, drawn natively in SwiftUI: the calendar, the
to-do lists, the energy dashboard, history, the logbook (activity), the map, the media browser, the user's
profile, and the settings pages: updates, repairs and discovered devices; those about the home's registries (areas and
floors, devices, entities, integrations, automations, scenes, scripts, helpers, labels, categories, tags, people, zones
and users, read-only where the frontend's editors have no native version yet); the data entry flows (adding an
integration or a helper, a discovered device's setup, an entry's options, a repair); the system's pages (its list, home information,
logs, network, storage, hardware, backups, analytics, about); voice assistants; dashboards; the energy configuration;
the developer tools (states, actions, template, events, statistics); and the repairs and updates summary the settings
open with (`DashboardConfigSummarySections`).

The system's pages, the dashboards' and voice assistants' settings and the developer tools are drawn the way the app's
settings are (grouped lists under the system's bar). They read the server through one host method,
`system(_:)`, with a `SystemServerRequest` naming what to read or do (the host names the command), and the developer
tools listen to events through `events(ofType:)`. A row that leads to another settings page
(`DashboardConfigNavigationRow`) asks the host where it goes by the page's address, through
`\.dashboardConfigDestination`: the host pushes the pages it draws, and any other is said to have no native version.
Their words are in `DashboardPanelStrings.system` (`DashboardSystemStrings`), the frontend's English by default.

It knows nothing of the app that shows it. A host conforms to `DashboardPanelsHost`: it hands over the
`DashboardContext` (states, the server's answers, actions), what the pages read beyond it (history, logbook,
energy statistics, repairs, discovery flows, the registries through `config(_:)`), where to keep a page's choices, its own surroundings (theme,
environment), presentations and view picker. The pages say their words through `DashboardPanelStrings`,
English unless the host sets its translations in `\.dashboardPanelStrings`, and each page takes the bar
items the host wants beside its own.

The energy cards a dashboard places (`energy-distribution`, `energy-usage-graph`, `energy-date-selection`…) are
drawn by the energy page's views over the same data when the host applies `dashboardEnergyCards(host:)` around
its dashboards: each `collection_key` shares a period, which an `energy-date-selection` card moves.

Data entry flows run in `DashboardDataEntryFlowPage`, a step at a time as the frontend's flow dialog shows them (forms,
menus, progress, external steps, the end of a flow), its words looked up in the server's translations by
`DataEntryFlowWords`. The page asks the server through one host method, `dataEntryFlow(_:)`, with a
`DataEntryFlowServerRequest` that carries the REST path and method of a flow's step as the frontend sends it
(`config/config_entries/flow`, `config/config_entries/options/flow`, `repairs/issues/fix`), or the WebSocket
command's fields (`integration/descriptions`, `frontend/get_translations`). Its default answers that the host runs
no flows. `DashboardCreateHelperPage` lists the helpers that can be set up and runs the flow of the one picked. The
"Add integration" page is the host's, which gives it to the settings' pages in `\.dashboardAddIntegration`; `dashboardDataEntryFlow(host:start:)` shows a flow in a sheet. Their words are in
`DashboardPanelStrings.flow` (`DashboardFlowStrings`).

The automation and script editors and the trace page say an action the way the frontend does ("Light: Turn on") and
label its fields in the server's words. They read them once, through the same `dataEntryFlow(.translations(…))`:
the `services` category for the integrations `get_services` has actions of, and the `triggers` and `conditions`
categories for the integrations whose own triggers and conditions a configuration uses. What they read is kept in
`DashboardContext.automationWords` (`AutomationServerWords`), which `DashboardContext.automationDescriber(_:)`
describes rows from. A host that only lets some translation categories through has to let these three through.

The details of the server's startup are `DashboardStartupProgressPage`, the frontend's `dialog-startup-progress`:
the step the startup is in, how many integrations are set up, the ones being set up now, and once the server runs how
long it took, what failed and the slowest integrations. `dashboardStartupProgress(host:isPresented:)` shows it in a
sheet. It follows the startup through two things the host answers: `coreState`, the state of the server's core, and
`bootstrapProgress()`, the messages of the server's `subscribe_bootstrap_progress` subscription (a stream that ends
before its first message is a server that tells nothing of its startup, which is then shown by its core's state
alone). The slowest integrations are read through `system(.integrationSetups)`. Its words are in
`DashboardPanelStrings.startup` (`DashboardStartupStrings`), which also holds what is said in passing while the
server starts and once it has.

`DashboardPanelsPreviewHost` is a host with fixture data and no server, for previews and tests.

## Tests

```sh
bundle exec fastlane test_dashboards
```

The snapshot tests draw each page on the preview host, light and dark, and the energy cards over a fixed day.
Their references were recorded on an iPhone 17 simulator running iOS 27.2, the one CI pins. To
record them again, set `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all` in the environment.
