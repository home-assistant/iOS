import HADashboardUIKit
import SwiftUI

/// A device's page (`ha-config-device-page`) with what can be done with the device: the page the
/// settings already draw, and a menu in the bar that edits the device's settings, enables a device
/// the user disabled, adds it to an automation, a script or a scene, downloads the diagnostics its
/// integrations hand out, goes to the devices that share its hardware, holds the menu of each of
/// its integrations' entries, and removes it from the integrations that let go of it, after
/// asking. The page is read again after a change, and left once the device is removed.
public struct RegistriesDevicePage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var entryModel: RegistriesConfigEntryActionsModel
    private let deviceId: String
    /// Goes up after each change, which draws the wrapped page again.
    @State private var version = 0
    @State private var registries: ConfigRegistries?
    @State private var diagnostics: [RegistriesDeviceDiagnosticsLink] = []
    @State private var linkedDeviceIds: [String] = []
    @State private var editing: ConfigDevice?
    @State private var isAddingTo = false
    @State private var removing: RegistriesConfigEntryDetails?
    /// What the server refused: the alert's title and what the server said.
    @State private var failure: (title: String, message: String)?

    public init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
        _entryModel = StateObject(wrappedValue: RegistriesConfigEntryActionsModel(host: host, read: {
            guard case let .success(devices) = await host.config(.devices),
                  let device = ConfigDevice.list(from: devices).first(where: { $0.id == deviceId }),
                  case let .success(entries) = await host.config(.configEntries(types: [])) else {
                return []
            }
            return RegistriesDeviceActions.entries(of: device, in: RegistriesConfigEntryDetails.list(from: entries))
        }))
    }

    /// The device's entries in full, the main one first.
    private func entries(of device: ConfigDevice) -> [RegistriesConfigEntryDetails] {
        RegistriesDeviceActions.entries(of: device, in: Array(entryModel.details.values))
    }

    public var body: some View {
        let device = registries?.device(deviceId)
        DashboardDevicePage(
            host: host,
            deviceId: deviceId,
            onAddTo: context.hass.user?.isAdmin == true ? { isAddingTo = true } : nil
        )
        .id(version)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let device, context.hass.user?.isAdmin == true {
                    menu(device)
                }
            }
        }
        .registriesSheet(host: host, item: $editing) { device in
            RegistriesDeviceEditPage(
                host: host,
                device: device,
                devices: registries?.devices ?? [],
                entries: registries?.configEntries ?? []
            ) {
                changed()
            }
        }
        .sheet(isPresented: $isAddingTo) {
            if let device {
                NavigationStack {
                    RegistriesDeviceAddToPage(
                        host: host,
                        device: device,
                        entities: registries?.entities(ofDevice: device.id) ?? []
                    )
                }
                .modifier(host.surroundings())
            }
        }
        .alert(
            strings.devices.confirmDeleteTitle,
            isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
            presenting: removing
        ) { _ in
            Button(strings.remove, role: .destructive) {
                Task { await remove() }
            }
            Button(strings.cancel, role: .cancel) {}
        } message: { details in
            Text(removalQuestion(details, device: device))
        }
        .alert(
            failure?.title ?? "",
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }),
            presenting: failure
        ) { _ in
            Button(strings.ok, role: .cancel) {}
        } message: { failure in
            Text(failure.message.isEmpty ? strings.unknownError : failure.message)
        }
        .modifier(RegistriesConfigEntryPresentations(host: host, model: entryModel))
        .task(id: deviceId) {
            entryModel.onChange = { changed() }
            await load()
        }
    }

    // MARK: The menu

    private func menu(_ device: ConfigDevice) -> some View {
        let entries = entries(of: device)
        let removals = RegistriesDeviceActions.removals(entries: entries)
        let linked = linkedDeviceIds.compactMap { registries?.device($0) }
        return Menu {
            Section {
                Button {
                    editing = device
                } label: {
                    Label(strings.devices.editSettings, systemSymbol: .pencil)
                }
                if device.disabledBy == .user {
                    Button {
                        Task { await enable() }
                    } label: {
                        Label(strings.devices.enable, systemSymbol: .playCircle)
                    }
                }
                Button {
                    isAddingTo = true
                } label: {
                    Label(strings.devices.addTo, systemSymbol: .plus)
                }
                .disabled(device.disabledBy != nil)
            }
            if !diagnostics.isEmpty {
                Section {
                    ForEach(diagnostics) { link in
                        Button {
                            Task { await download(link) }
                        } label: {
                            Label(
                                diagnostics.count > 1
                                    ? strings.devices.downloadDiagnosticsIntegration(
                                        context.presenter.integrationName(link.domain)
                                    )
                                    : strings.devices.downloadDiagnostics,
                                systemSymbol: .squareAndArrowDown
                            )
                        }
                    }
                }
            }
            if !linked.isEmpty {
                Section(strings.devices.linkedDevicesHeading) {
                    ForEach(linked) { linkedDevice in
                        Button(linkedDevice.displayName ?? unnamed(linkedDevice)) {
                            context.perform(.navigate(path: "/config/devices/device/\(linkedDevice.id)"))
                        }
                    }
                }
            }
            if !entries.isEmpty {
                Section {
                    ForEach(entries) { details in
                        Menu(details.entry.title) {
                            RegistriesConfigEntryMenuItems(model: entryModel, entry: details.entry)
                        }
                    }
                }
            }
            if !removals.isEmpty {
                Section {
                    ForEach(removals) { details in
                        Button(role: .destructive) {
                            removing = details
                        } label: {
                            Label(
                                entries.count > 1
                                    ? strings.devices.deleteDeviceIntegration(
                                        context.presenter.integrationName(details.entry.domain)
                                    )
                                    : strings.devices.deleteDevice,
                                systemSymbol: .trash
                            )
                        }
                    }
                }
            }
        } label: {
            Label(strings.devices.menu, systemSymbol: .ellipsisCircle)
        }
    }

    private func unnamed(_ device: ConfigDevice) -> String {
        strings.devices.unnamedDevice(strings.devices.typeName(device.isService))
    }

    /// What removing the device asks: from which integration, when it has more than one.
    private func removalQuestion(_ details: RegistriesConfigEntryDetails, device: ConfigDevice?) -> String {
        guard let device, entries(of: device).count > 1 else {
            return strings.devices.confirmDelete
        }
        return strings.devices.confirmDeleteIntegration(context.presenter.integrationName(details.entry.domain))
    }

    // MARK: Reading and changing

    private func load() async {
        if let devices = await host.config(.devices, ConfigDevice.list(from:)),
           let entities = await host.config(.entities, ConfigEntity.list(from:)),
           let entries = await host.config(.configEntries(types: []), ConfigEntry.list(from:)) {
            registries = ConfigRegistries(devices: devices, entities: entities, configEntries: entries)
        }
        await entryModel.load()
        guard let device = registries?.device(deviceId) else {
            return
        }
        if case let .success(answer) = await host.registries(.linkedDevices(deviceId: deviceId)) {
            linkedDeviceIds = RegistriesDeviceActions.linkedDeviceIds(from: answer)
        }
        guard context.hass.components.contains("diagnostics") else {
            diagnostics = []
            return
        }
        let entries = entries(of: device)
        var handlers: [String: RegistriesDiagnosticsHandler] = [:]
        for domain in Set(entries.filter { $0.entry.state == .loaded }.map(\.entry.domain)) {
            if case let .success(value) = await host.registries(.diagnosticsHandler(domain: domain)),
               let handler = RegistriesDiagnosticsHandler(value: value) {
                handlers[domain] = handler
            }
        }
        diagnostics = RegistriesDeviceActions.diagnostics(deviceId: deviceId, entries: entries, handlers: handlers)
    }

    /// The server changed the device: the wrapped page and the menu are read again.
    private func changed() {
        version += 1
        Task { await load() }
    }

    private func enable() async {
        if let message = await host.registriesError(RegistriesDeviceEditor.enableRequest(deviceId: deviceId)) {
            failure = (strings.devices.updateDeviceError, message)
            return
        }
        changed()
    }

    private func download(_ link: RegistriesDeviceDiagnosticsLink) async {
        guard let url = await RegistriesDiagnosticsDownload.url(of: link.path, host: host) else {
            failure = (strings.devices.downloadDiagnostics, "")
            return
        }
        openURL(url)
    }

    private func remove() async {
        if let message = await host.registriesError(.removeDevice(deviceId: deviceId)) {
            failure = (strings.devices.errorDelete, message)
            return
        }
        dismiss()
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesDevicePage(host: host, deviceId: "ceiling_light")
    }
    .environmentObject(host.context)
}
