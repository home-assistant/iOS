import HADashboardUIKit
import SwiftUI

/// The voice assistants page of Home Assistant's settings (`ha-config-voice-assistants-assistants`
/// with its `assist-pref` card): the Assist pipelines, each with what the frontend's menu offers
/// (start a conversation, set as preferred, debug, duplicate, delete), adding one, whether new
/// entities are exposed, and the ways to the exposed entities and the Assist devices; under it,
/// what Cloud adds for someone who is not signed in (`cloud-discover`).
public struct DashboardVoiceAssistantsScreen<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.openURL) private var openURL
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<VoiceAssistPipelines>.loading
    @State private var exposesNew: Bool?
    @State private var exposed = ExposedEntities()
    @State private var cloud: CloudStatus?
    @State private var edit: DashboardAssistPipelineEdit?
    @State private var deleting: AssistPipeline?
    @State private var alert: String?
    /// The pipeline whose past runs are pushed, from its menu.
    @State private var debugging: String?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(pipelines):
                content(pipelines)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
        .navigationDestination(
            isPresented: Binding(get: { debugging != nil }, set: { if !$0 { debugging = nil } })
        ) {
            // The host's page for the address when it draws one, as for any link; else this one.
            if let debugging {
                if let page = destination(VoiceRoute.debug(pipelineId: debugging).address) {
                    page
                } else {
                    DashboardAssistDebugPage(host: host, pipelineId: debugging)
                        .modifier(host.surroundings())
                }
            }
        }
        .sheet(item: $edit) { edit in
            NavigationStack {
                DashboardAssistPipelineEditor(
                    host: host,
                    edit: edit,
                    hasCloudSubscription: cloud?.isLoggedIn == true && cloud?.hasActiveSubscription == true
                ) {
                    Task { await load() }
                }
            }
            .modifier(host.surroundings())
        }
        .alert(
            alert ?? "",
            isPresented: Binding(get: { alert != nil }, set: { if !$0 { alert = nil } })
        ) {
            Button(strings.ok, role: .cancel) {}
        }
    }

    private func content(_ pipelines: VoiceAssistPipelines) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                assistCard(pipelines)
                if let cloud, !cloud.isLoggedIn {
                    discoverCard
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .refreshable {
            await load()
        }
    }

    private func assistCard(_ pipelines: VoiceAssistPipelines) -> some View {
        HACard {
            HStack {
                Text(verbatim: strings.assistantName(.assist))
                    .haFont(.title2)
                Spacer(minLength: DesignSystem.Spaces.one)
                Button {
                    if let url = URL(string: "https://www.home-assistant.io/docs/assist/") {
                        openURL(url)
                    }
                } label: {
                    MaterialDesignIconsImage(icon: .helpCircleOutlineIcon, size: 24)
                        .haTextStyle(.secondary)
                }
                .accessibilityLabel(strings.learnHowItWorks)
            }
            .padding(.horizontal, DesignSystem.Spaces.two)
            .padding(.top, DesignSystem.Spaces.oneAndHalf)
            .padding(.bottom, DesignSystem.Spaces.one)
            ForEach(pipelines.pipelines) { pipeline in
                pipelineRow(pipeline, in: pipelines)
            }
            HAAddChipButton(strings.addAssistant, icon: .plusIcon) {
                edit = DashboardAssistPipelineEdit(pipelineId: nil, draft: nil)
            }
            .padding(.horizontal, DesignSystem.Spaces.two)
            .padding(.vertical, DesignSystem.Spaces.one)
            HAListItemSwitch(
                headline: strings.exposeNewEntities,
                supportingText: strings.exposeNewEntitiesInfo,
                isOn: Binding(get: { exposesNew ?? false }, set: { setExposesNew($0) })
            )
            .disabled(exposesNew == nil)
            .padding(.horizontal, DesignSystem.Spaces.two)
            Divider()
            DashboardVoiceLink(
                host: host,
                address: VoiceRoute.expose(assistants: [VoiceAssistant.assist.rawValue]).address + "&historyBack"
            ) {
                DashboardVoiceRowLabel(headline: strings.exposedEntities(exposedCount))
            }
            if satelliteCount > 0 {
                DashboardVoiceLink(host: host, address: VoiceRoute.assistDevices.address) {
                    DashboardVoiceRowLabel(headline: strings.assistDevicesCount(satelliteCount))
                }
            }
        }
    }

    private func pipelineRow(_ pipeline: AssistPipeline, in pipelines: VoiceAssistPipelines) -> some View {
        let isPreferred = pipeline.id == pipelines.preferredId
        return HAListItemButton {
            open(pipeline)
        } content: {
            HAListItemText(
                headline: pipeline.name,
                supportingText: pipeline.isConversationEntity
                    ? integrationName(of: pipeline.id)
                    : locale.localizedString(forIdentifier: pipeline.language) ?? pipeline.language
            )
        } start: {
            EmptyView()
        } end: {
            HStack(spacing: DesignSystem.Spaces.one) {
                if isPreferred {
                    MaterialDesignIconsImage(icon: .starIcon, size: 20)
                        .accessibilityLabel(strings.preferred)
                }
                menu(pipeline, isPreferred: isPreferred)
            }
        }
    }

    private func menu(_ pipeline: AssistPipeline, isPreferred: Bool) -> some View {
        Menu {
            Button {
                host.startConversation(pipelineId: pipeline.id)
            } label: {
                Label(strings.startConversation, systemSymbol: .textBubble)
            }
            if !pipeline.isConversationEntity {
                Button {
                    Task { await setPreferred(pipeline) }
                } label: {
                    Label(strings.setAsPreferred, systemSymbol: .star)
                }
                .disabled(isPreferred)
            }
            Button {
                debugging = pipeline.id
            } label: {
                Label(strings.debug, systemSymbol: .ant)
            }
            if !pipeline.isConversationEntity {
                Button {
                    edit = DashboardAssistPipelineEdit(
                        pipelineId: nil,
                        draft: pipeline.draft.duplicate(named: strings.duplicateName(pipeline.name))
                    )
                } label: {
                    Label(strings.duplicate, systemSymbol: .plusSquareOnSquare)
                }
                Divider()
                Button(role: .destructive) {
                    askToDelete(pipeline)
                } label: {
                    Label(strings.delete, systemSymbol: .trash)
                }
            }
        } label: {
            MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(strings.menu)
        .confirmationDialog(
            strings.deleteConfirmTitle(pipeline.name),
            isPresented: .asking($deleting, about: pipeline),
            titleVisibility: .visible
        ) {
            Button(strings.delete, role: .destructive) {
                Task { await delete(pipeline) }
            }
            Button(strings.cancel, role: .cancel) {}
        } message: {
            Text(strings.deleteConfirmText(pipeline.name))
        }
    }

    private var discoverCard: some View {
        HACard(header: strings.discoverTitle) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                feature(.googleAssistantIcon, strings.discoverAssistantsTitle, strings.discoverAssistantsText)
                feature(.commentProcessingOutlineIcon, strings.discoverSpeechTitle, strings.discoverSpeechText)
                feature(.webIcon, strings.discoverRemoteTitle, strings.discoverRemoteText)
                Button {
                    host.context.perform(.openURL("https://www.nabucasa.com"))
                } label: {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        Text(strings.discoverAndMore)
                        MaterialDesignIconsImage(icon: .openInNewIcon, size: 16)
                    }
                }
                .buttonStyle(.textButton)
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, DesignSystem.Spaces.two)
            .padding(.bottom, DesignSystem.Spaces.one)
            // Signing in and up are the cloud integration's.
            if host.context.hass.components.contains("cloud") {
                Divider()
                HStack(spacing: DesignSystem.Spaces.two) {
                    DashboardVoiceLink(host: host, address: VoiceRoute.cloud(.login).address) {
                        Text(strings.discoverSignIn)
                    }
                    .buttonStyle(.textButton)
                    Spacer(minLength: 0)
                    DashboardVoiceLink(host: host, address: VoiceRoute.cloud(.register).address) {
                        Text(strings.discoverTry)
                    }
                    .buttonStyle(.primaryButton)
                }
                .padding(DesignSystem.Spaces.two)
            }
        }
    }

    private func feature(_ icon: MaterialDesignIcons, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(Color.haPrimary)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(title)
                    .haFont(.system(size: 16, weight: .medium))
                Text(text)
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// The entities exposed to Assist that have a state, as the frontend counts them.
    private var exposedCount: Int {
        exposed.entityIds(exposedTo: .assist).filter { host.context.states.entity($0) != nil }.count
    }

    /// The Assist satellites that are available.
    private var satelliteCount: Int {
        host.context.hass.entities.keys.filter { entityId in
            entityId.hasPrefix("assist_satellite.") && host.context.states.entity(entityId).map {
                $0.state != "unavailable"
            } == true
        }.count
    }

    private func integrationName(of entityId: String) -> String {
        host.context.hass.entities[entityId]?.platform.map(host.context.presenter.integrationName) ?? ""
    }

    /// A tap on a pipeline (`_editPipeline`): its editor, or for a conversation entity its
    /// integration's settings, which its details lead to.
    private func open(_ pipeline: AssistPipeline) {
        if pipeline.isConversationEntity {
            host.context.perform(.moreInfo(entityId: pipeline.id))
        } else {
            edit = DashboardAssistPipelineEdit(pipelineId: pipeline.id, draft: pipeline.draft)
        }
    }

    private func askToDelete(_ pipeline: AssistPipeline) {
        if state.value?.canDelete(pipeline.id) == false {
            alert = strings.deleteErrorPreferred
        } else {
            deleting = pipeline
        }
    }

    private func delete(_ pipeline: AssistPipeline) async {
        switch await host.voice(.deletePipeline(id: pipeline.id)) {
        case .success:
            await load()
        case let .failure(error):
            alert = error.message ?? strings.failed
        }
    }

    private func setPreferred(_ pipeline: AssistPipeline) async {
        switch await host.voice(.setPreferredPipeline(id: pipeline.id)) {
        case .success:
            await load()
        case let .failure(error):
            alert = error.message ?? strings.failed
        }
    }

    private func setExposesNew(_ value: Bool) {
        guard let before = exposesNew, before != value else {
            return
        }
        exposesNew = value
        Task {
            if case .failure = await host.voice(.setExposesNewEntities(
                assistant: VoiceAssistant.assist.rawValue,
                value
            )) {
                exposesNew = before
            }
        }
    }

    private func load() async {
        switch await host.voice(.pipelines) {
        case let .success(value):
            state = .loaded(VoiceAssistPipelines(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
        exposesNew = await host.voice(.exposesNewEntities(assistant: VoiceAssistant.assist.rawValue)) {
            $0["expose_new"]?.boolValue
        } ?? exposesNew
        exposed = await host.voice(.exposedEntities, ExposedEntities.init(value:)) ?? exposed
        // A server without Cloud answers nothing: nobody is signed in then.
        cloud = await host.voice(.cloudStatus, CloudStatus.init(value:)) ?? CloudStatus()
    }
}

#Preview {
    NavigationStack {
        DashboardVoiceAssistantsScreen(host: DashboardVoicePreviewHost())
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
