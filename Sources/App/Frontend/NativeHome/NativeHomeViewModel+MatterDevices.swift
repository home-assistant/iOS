import HADashboardPanelsKit
import Shared

/// Adding a Matter device with the system's own set-up, as the web view does when the frontend asks for
/// it over the external bus.
extension NativeHomeViewModel {
    var canAddMatterDevices: Bool {
        Current.matter.isAvailable
    }

    func handOverThreadNetwork(_ network: HADashboardValue?) async -> String? {
        let address = network?["mac_extended_address"]?.stringValue ?? ""
        let dataset = network?["active_operational_dataset"]?.stringValue ?? ""
        let extendedPANID = network?["extended_pan_id"]?.stringValue ?? ""
        let isComplete = ![address, dataset, extendedPANID].contains("")
        // Read by the Matter extension, which picks the network the device joins.
        Current.settingsStore.matterLastPreferredNetWorkMacExtendedAddress = isComplete ? address : nil
        Current.settingsStore.matterLastPreferredNetWorkActiveOperationalDataset = isComplete ? dataset : nil
        Current.settingsStore.matterLastPreferredNetWorkExtendedPANID = isComplete ? extendedPANID : nil
        guard isComplete else {
            return nil
        }
        do {
            // The system only joins a network whose credentials are in its keychain.
            try await Current.matter.threadClientService.saveCredential(
                macExtendedAddress: address,
                operationalDataSet: dataset
            )
            return nil
        } catch {
            Current.Log.error("Saving the Thread credentials for a Matter device failed: \(error)")
            return error.localizedDescription
        }
    }

    func addMatterDevice() async -> Result<String?, DashboardPanelError> {
        do {
            return try await .success(Current.matter.commission(server).async())
        } catch {
            Current.Log.error("Adding a Matter device failed: \(error)")
            return .failure(DashboardPanelError(message: nil))
        }
    }
}
