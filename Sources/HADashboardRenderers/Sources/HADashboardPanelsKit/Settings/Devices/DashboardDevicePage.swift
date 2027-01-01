import HADashboardUIKit
import SwiftUI

/// A device's page of Home Assistant's settings (`ha-config-device-page`), drawn the way the
/// app's settings are: what the device is, the integrations that provide it, its entities sorted
/// as the frontend sorts them (controls, sensors, configuration, diagnostic…), the devices
/// connected through it, its automations, scripts and scenes, and what happened to it lately.
public struct DashboardDevicePage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dashboardIntegrationElements) private var elements
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    private let deviceId: String
    /// Adds the device to an automation, a script or a scene; `nil` where that cannot be done.
    private let onAddTo: (() -> Void)?
    @State private var registries: ConfigRegistries?
    @State private var related = RelatedItems()
    @State private var hasFailed = false
    /// What happened to its entities in the last day, newest first; `nil` until it is read.
    @State private var events: [HADashboardValue]?
    @State private var now = Date()
    /// The entry of the activity whose details are open.
    @State private var openEntry: DashboardLogbookEntryTarget?

    public init(host: Host, deviceId: String, onAddTo: (() -> Void)? = nil) {
        self.host = host
        self.deviceId = deviceId
        self.onAddTo = onAddTo
    }

    public var body: some View {
        let device = registries?.device(deviceId)
        Group {
            if let registries, let device {
                list(device, registries: registries)
            } else if registries != nil {
                HAEmptyStateView(icon: .devicesIcon, description: strings.config.deviceNotFound) {}
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(device.map { $0.displayName ?? strings.config.unnamedDevice } ?? "")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if let url = device?.configurationURL.flatMap(URL.init(string:)), url.scheme?.hasPrefix("http") == true {
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: url) {
                        Label(strings.config.deviceVisit, systemSymbol: .arrowUpRightSquare)
                    }
                }
            }
        }
        .navigationDestination(isPresented: Binding(
            get: { openEntry != nil },
            set: {
                if !$0 {
                    openEntry = nil
                }
            }
        )) {
            if let openEntry {
                DashboardLogbookEntryDetails(entry: openEntry.entry, now: now, isPushed: true)
                    .haThemedText()
                    .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                    .haThemedNavigationTitle()
                    .environmentObject(context)
            }
        }
        .task(id: deviceId) {
            await load()
        }
    }

    private func list(_ device: ConfigDevice, registries: ConfigRegistries) -> some View {
        let entities = registries.entities(ofDevice: device.id)
        let connected = registries.devices.filter { $0.viaDeviceId == device.id }
        let children = registries.devices.filter { $0.parentDeviceId == device.id }
        return HAInsetList {
            if let disabledBy = device.disabledBy {
                Section {
                    Label {
                        Text(strings.config.deviceDisabledBy(device.isService, disabledBy))
                    } icon: {
                        Image(systemSymbol: .exclamationmarkTriangleFill)
                            .foregroundStyle(Color.haWarningColor)
                    }
                }
            }
            DashboardDeviceInfoSection(host: host, device: device, registries: registries)
            if let integrations = elements.devicePage(
                device,
                device.orderedConfigEntries.compactMap { registries.entry($0)?.domain }
            ) {
                integrations
            }
            Section(strings.config.columnIntegration) {
                ForEach(device.orderedConfigEntries, id: \.self) { entryId in
                    if let entry = registries.entry(entryId) {
                        DashboardConfigEntryLink(host: host, entry: entry)
                    }
                }
            }
            if entities.isEmpty {
                Section(strings.config.entitiesControl) {
                    DashboardConfigEmptyRow(text: strings.config.entitiesNone)
                }
            }
            ForEach(DeviceEntityCategory.allCases, id: \.self) { category in
                let inCategory = entities.filter { DeviceEntityCategory(entity: $0) == category }
                if !inCategory.isEmpty {
                    DashboardDeviceEntitiesSection(
                        title: title(of: category),
                        entities: inCategory,
                        deviceName: device.displayName ?? strings.config.unnamedDevice,
                        showsDisabled: device.disabledBy != nil
                    )
                }
            }
            if !children.isEmpty {
                Section(strings.config.deviceChildDevices) {
                    ForEach(children) { child in
                        DashboardDeviceLink(host: host, device: child, registries: registries)
                    }
                }
            }
            if !connected.isEmpty {
                Section(strings.config.deviceConnectedDevices) {
                    ForEach(connected) { child in
                        DashboardDeviceLink(host: host, device: child, registries: registries)
                    }
                }
            }
            DashboardDeviceRelatedSections(host: host, device: device, related: related, onAddTo: onAddTo)
            if let events {
                DashboardDeviceActivitySection(deviceId: device.id, events: events, now: now) { entry in
                    openEntry = DashboardLogbookEntryTarget(entry: entry)
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func title(of category: DeviceEntityCategory) -> String {
        switch category {
        case .control: strings.config.entitiesControl
        case .sensor: strings.config.entitiesSensor
        case .notify: strings.config.entitiesNotify
        case .event: strings.config.entitiesEvent
        case .assist: strings.config.entitiesAssist
        case .config: strings.config.entitiesConfig
        case .diagnostic: strings.config.entitiesDiagnostic
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        let relatedItems = await host.config(.related(.device, id: deviceId), RelatedItems.init(value:))
        hasFailed = loaded == nil
        registries = loaded ?? registries
        related = relatedItems ?? related
        await loadActivity()
    }

    private func loadActivity() async {
        guard context.hass.components.contains("logbook"), let registries else {
            return
        }
        let entityIds = registries.entities(ofDevice: deviceId).filter { $0.disabledBy == nil }.map(\.entityId)
        let end = Date()
        // Asked for no entity, the server says what happened to all of them.
        let loaded = entityIds.isEmpty ? [] : await host.logbook(
            of: entityIds,
            in: DateInterval(start: end.addingTimeInterval(-24 * 60 * 60), end: end)
        )
        now = end
        events = loaded ?? events
    }
}

#Preview {
    NavigationStack {
        DashboardDevicePage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            deviceId: "ceiling_light"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
