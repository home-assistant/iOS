import HADashboardPanelsKit
import Shared
import SwiftUI

/// What the bar's "Add to Home Assistant" does, as the frontend's.
extension NativeHomeViewModel {
    /// Adding is an administrator's.
    var canAdd: Bool {
        context.hass.user?.isAdmin == true
    }

    /// Opens what adds something: a sheet over the page, or the automations' editor.
    func add(_ addition: NativeHomeAddition) {
        router.areaSheet = nil
        switch addition {
        case .automation: router.openPage("/config/automation/edit/new")
        case .deviceOrIntegration, .area, .person: router.addition = addition
        }
    }

    /// The setup of an integration is over, finished or not.
    func integrationSetupEnded(_ step: DataEntryFlowStep?) {
        Task {
            await finishAddingIntegration(step)
        }
    }

    /// Goes to what an integration's setup made: its device when it has just one, else the
    /// integration's page. A setup that was left or refused made nothing, and the list stays.
    ///
    /// The server is asked for the devices once the sheet is gone. A user who went elsewhere or
    /// opened something else before it answers is left there.
    func finishAddingIntegration(_ step: DataEntryFlowStep?) async {
        guard let step, step.type == .createEntry else {
            return
        }
        router.addition = nil
        let place = router.place
        let entryId = step.result?["entry_id"]?.stringValue
        let domain = step.result?["domain"]?.stringValue ?? step.handler
        var devices: [ConfigDevice] = []
        if let entryId, case let .success(value) = await config(.devices) {
            devices = ConfigDevice.list(from: value).filter { $0.configEntries.contains(entryId) }
        }
        guard router.place == place else {
            return
        }
        if devices.count == 1, let device = devices.first {
            router.openPage("/config/devices/device/\(device.id)")
        } else {
            router.openPage("/config/integrations/integration/\(domain)")
        }
    }

    func sayAreaIsCreated(_ areaId: String) {
        sayItIsAdded(
            FrontendStrings.uiPanelLovelaceMenuCreateAreaSuccess,
            actionTitle: FrontendStrings.uiPanelLovelaceMenuCreateAreaAction,
            address: "/config/areas/area/\(areaId)"
        )
    }

    func sayPersonIsAdded() {
        sayItIsAdded(
            FrontendStrings.uiPanelLovelaceMenuAddPersonSuccess,
            actionTitle: FrontendStrings.uiPanelLovelaceMenuAddPersonAction,
            address: "/config/person"
        )
    }

    /// Says that something was added, with a way to it.
    private func sayItIsAdded(_ title: String, actionTitle: String, address: String) {
        if #available(iOS 18, *) {
            let id = "native-home-added"
            ToastPresenter.shared.show(
                toast: Toast(
                    id: id,
                    symbol: .checkmarkCircleFill,
                    symbolForegroundStyle: (.white, .green),
                    title: title,
                    message: "",
                    action: { [weak self] in
                        ToastPresenter.shared.hide(id: id)
                        self?.router.openPage(address)
                    },
                    actionTitle: actionTitle
                ),
                duration: 5
            )
        }
    }
}
