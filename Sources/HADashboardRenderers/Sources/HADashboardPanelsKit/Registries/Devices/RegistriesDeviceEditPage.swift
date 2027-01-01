import HADashboardUIKit
import SwiftUI

/// A device's settings (`dialog-device-registry-detail`): the name the user gives it, its area,
/// its labels, and whether it is enabled, with what disabling does and what disabled it.
///
/// Disabling the last device of an integration's entry first asks whether to disable the entry
/// instead, as the device page does (`_showSettings`).
struct RegistriesDeviceEditPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    let device: ConfigDevice
    /// Every device and entry of the home, which decide what disabling the device asks.
    var devices: [ConfigDevice] = []
    var entries: [ConfigEntry] = []
    var onDone: () -> Void = {}
    @State private var question: ConfigEntry?
    @State private var answer: CheckedContinuation<Bool, Never>?
    @State private var isSayingToRestart = false
    @State private var restartSaid: CheckedContinuation<Void, Never>?

    var body: some View {
        RegistriesFormPage(
            host: host,
            title: device.displayName ?? strings.devices.unnamedDevice(strings.devices.typeName(device.isService)),
            fields: RegistriesDeviceEditor.fields(for: device),
            data: RegistriesDeviceEditor.data(of: device),
            labels: RegistriesDeviceEditor.labels(strings, device: device),
            helpers: RegistriesDeviceEditor.helpers(strings, device: device),
            saveTitle: strings.devices.update,
            needsChange: true,
            save: { data in
                await save(data)
            },
            onDone: onDone
        )
        .alert(
            strings.devices.confirmDisableEntryTitle,
            isPresented: Binding(get: { question != nil }, set: { isPresented in
                if !isPresented {
                    resolve(false)
                }
            }),
            presenting: question
        ) { _ in
            Button(strings.devices.yes, role: .destructive) {
                resolve(true)
            }
            Button(strings.devices.no, role: .cancel) {
                resolve(false)
            }
        } message: { entry in
            Text(strings.devices.confirmDisableEntryMessage(entry.title))
        }
        .alert(strings.entries.disableRestartConfirm, isPresented: $isSayingToRestart) {
            Button(strings.ok, role: .cancel) {}
        }
        .onChange(of: isSayingToRestart) { isShown in
            if !isShown {
                restartSaid?.resume()
                restartSaid = nil
            }
        }
    }

    private func resolve(_ isConfirmed: Bool) {
        answer?.resume(returning: isConfirmed)
        answer = nil
        question = nil
    }

    private func ask(_ entry: ConfigEntry) async -> Bool {
        await withCheckedContinuation { continuation in
            answer = continuation
            question = entry
        }
    }

    private func save(_ data: [String: HADashboardValue]) async -> String? {
        var disabledEntryInstead = false
        if RegistriesDeviceEditor.isDisabling(data, device: device) {
            let candidates = RegistriesDeviceEditor.entriesToDisableInstead(
                of: device,
                devices: devices,
                entries: entries
            )
            for entry in candidates {
                guard await ask(entry) else {
                    continue
                }
                switch await host.registries(.disableConfigEntry(entryId: entry.entryId)) {
                case let .success(answer):
                    disabledEntryInstead = true
                    if RegistriesConfigEntryDetails.requiresRestart(answer) {
                        // One alert at a time: the question has to be gone before the notice shows.
                        try? await Task.sleep(nanoseconds: 400_000_000)
                        await withCheckedContinuation { continuation in
                            restartSaid = continuation
                            isSayingToRestart = true
                        }
                    }
                case let .failure(error):
                    let message = error.message ?? ""
                    return message.isEmpty ? strings.entries.disableError : message
                }
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
        }
        let request = RegistriesDeviceEditor.request(data, device: device, disabledEntryInstead: disabledEntryInstead)
        guard let failure = await host.registriesError(request) else {
            return nil
        }
        return failure.isEmpty ? strings.devices.updateDeviceError : failure
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesDeviceEditPage(
            host: host,
            device: ConfigDevice(
                id: "ceiling_light",
                name: "Hue color lamp 1",
                nameByUser: "Ceiling light",
                areaId: "living_room",
                labels: ["energy_saving"]
            )
        )
    }
    .environmentObject(host.context)
}
