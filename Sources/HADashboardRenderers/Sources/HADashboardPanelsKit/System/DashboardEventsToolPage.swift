import HADashboardUIKit
import SwiftUI

/// The developer tools' events (`tools-event`), drawn the way the app's settings are: an event to
/// fire, with its data in YAML, the event types something listens to, and the events of a type to
/// listen to, newest first, each with its data.
public struct DashboardEventsToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var eventType = ""
    @State private var eventData = ""
    @State private var subscribeTo: String
    @State private var isListening: Bool
    @State private var filter: String
    @State private var log = ServerEventLog()
    @State private var listeners: [ServerEventListener] = []
    @State private var showsListeners: Bool
    @State private var version: String?
    @State private var message: String?

    /// - Parameters:
    ///   - subscribeTo: the event type to listen to on opening.
    ///   - filter: what an event has to contain to be listed.
    ///   - isListening: whether the page listens on opening.
    ///   - showsListeners: whether the event types something listens to are unfolded on opening.
    public init(
        host: Host,
        subscribeTo: String = "",
        filter: String = "",
        isListening: Bool = false,
        showsListeners: Bool = false
    ) {
        self.host = host
        self._subscribeTo = State(initialValue: subscribeTo)
        self._filter = State(initialValue: filter)
        self._showsListeners = State(initialValue: showsListeners)
        self._isListening = State(initialValue: isListening)
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        HAInsetList {
            Section {
                TextField(strings.eventsType, text: $eventType)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                VStack(alignment: .leading, spacing: 4) {
                    Text(strings.eventsData)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                    TextEditor(text: $eventData)
                        .haFont(.footnote.monospaced())
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .frame(minHeight: 80)
                        .haCodeEditorSurface()
                }
                Button(strings.eventsFire) {
                    Task {
                        await fire()
                    }
                }
                .disabled(eventType.trimmingCharacters(in: .whitespaces).isEmpty)
            } header: {
                Text(strings.eventsFire)
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(strings.eventsDescription)
                    if let documentation {
                        Link(strings.eventsDocumentation, destination: documentation)
                            .haFont(.footnote)
                    }
                }
            }
            if !listeners.isEmpty {
                listenersSection
            }
            subscriptionSection
            eventSections
        }
        .navigationTitle(strings.toolsEvents)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
        .task(id: isListening) {
            guard isListening else {
                return
            }
            let filter = ServerEventFilter(filter)
            for await event in host.events(ofType: subscribedType) {
                log.receive(event, filter: filter)
            }
        }
        .alert(
            message ?? "",
            isPresented: Binding(get: { message != nil }, set: {
                if !$0 {
                    message = nil
                }
            })
        ) {
            Button(panelStrings.okLabel, role: .cancel) {}
        }
    }

    // MARK: Sections

    /// The event types something listens to; tapping one writes it in the fields, as the web does.
    private var listenersSection: some View {
        Section {
            DisclosureGroup(strings.eventsActiveListeners, isExpanded: $showsListeners) {
                ForEach(listeners) { listener in
                    Button {
                        select(listener)
                    } label: {
                        LabeledContent {
                            Text(strings.eventsListenerCount(listener.listenerCount))
                                .haFont(.footnote)
                        } label: {
                            Text(verbatim: listener.event)
                                .foregroundStyle(.tint)
                        }
                    }
                }
            }
        }
    }

    private var subscriptionSection: some View {
        Section {
            LabeledContent {
                TextField(strings.eventsSubscribeTo, text: $subscribeTo)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .disabled(isListening)
            } label: {
                if isListening {
                    Text(strings.eventsListeningTo)
                        .haTextStyle(.secondary)
                }
            }
            TextField(strings.eventsFilter, text: $filter)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .disabled(isListening)
            Button(isListening ? strings.eventsStopListening : strings.eventsStartListening) {
                isListening.toggle()
            }
            .disabled(subscribedType.isEmpty)
            if !log.isEmpty || log.ignoredCount > 0 {
                Button(strings.eventsClear, role: .destructive) {
                    log.clear()
                }
            }
        } header: {
            Text(strings.eventsListen)
        } footer: {
            Text(filterNote)
        }
    }

    @ViewBuilder
    private var eventSections: some View {
        if log.isEmpty {
            Section {
                Text(isListening ? strings.eventsWaiting : strings.eventsSubscribePrompt)
                    .haTextStyle(.secondary)
            }
        }
        ForEach(log.entries) { event in
            Section {
                Text(event.value.displayText)
                    .haFont(.footnote.monospaced())
                    .textSelection(.enabled)
            } header: {
                Text(header(of: event))
                    .textCase(nil)
            }
        }
        if log.hasRolledOver {
            Section {} footer: {
                Text(strings.eventsBufferDisclaimer(ServerEventLog.maximumCount))
            }
        }
    }

    // MARK: Texts

    /// What the filter does, and how many events it left out.
    private var filterNote: String {
        log.ignoredCount == 0
            ? strings.eventsFilterHelper
            : strings.eventsFilterHelper + " " + strings.eventsFilterIgnored(log.ignoredCount)
    }

    private var documentation: URL? {
        URL(string: DocumentationAddress.url(version: version, path: "/docs/configuration/events/"))
    }

    /// "Event 3 fired at 12:00:00"
    private func header(of event: ServerEventLog.Entry) -> String {
        let time = event.value["time_fired"]?.stringValue.flatMap(BackupsInfo.date(from:))
            .map(host.context.presenter.timeWithSecondsText) ?? ""
        return strings.eventsEventFired("\(event.id)", time)
    }

    // MARK: Actions

    private var subscribedType: String {
        subscribeTo.trimmingCharacters(in: .whitespaces)
    }

    /// The event to fire, and the one to subscribe to while nothing is being listened to.
    private func select(_ listener: ServerEventListener) {
        eventType = listener.event
        if !isListening {
            subscribeTo = listener.event
        }
    }

    /// The event types something listens to, and the server's version, which says what
    /// documentation to open.
    private func load() async {
        if case let .success(configuration) = await host.system(.coreConfiguration) {
            version = configuration["version"]?.stringValue
        }
        guard let pagesHost = host as? any DashboardSystemPagesHost,
              case let .success(answer) = await pagesHost.systemPages(.eventListeners) else {
            return
        }
        listeners = ServerEventListener.list(from: answer)
    }

    /// `fire_event`, with the data read from YAML.
    private func fire() async {
        let type = eventType.trimmingCharacters(in: .whitespaces)
        let data: HADashboardValue
        do {
            let text = eventData.trimmingCharacters(in: .whitespacesAndNewlines)
            data = text.isEmpty ? [:] : try HADashboardValue(yaml: text)
        } catch {
            message = strings.actionsInvalidYAML
            return
        }
        switch await host.system(.fireEvent(type: type, data: data)) {
        case .success:
            message = strings.eventsFired(type)
        case let .failure(error):
            message = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardEventsToolPage(host: DashboardPanelsPreviewHost())
    }
}
