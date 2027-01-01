import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The forms of the settings and dashboards with the system's components, as "Use platform components"
/// draws them: the pages of the other suites, whose references are of the frontend's look.
enum PlatformFormSnapshotPage: String, CaseIterable {
    case newArea
    case area
    case label
    case person
    case zone
    case tag
    case user
    case device
    case schedule
    case entitySettings
    case entityVoice
    case flow
    case flowMenu
    case flowDone
    case flowDevices
    case dashboard
    case resource
    case takeControl
    case energyBattery
    case mfaSetup
    case assistant
    case backupKey
    case setState
    case blueprintImport
    case general
    case profile
    case cloudSignIn
    case cloudSpeech
    case backupLocations
    case failedFlow
    case actions
    case energyIssues
    case labs
    case automationEditorSheet
    case appRegistry
    case appUninstall

    /// Taller than a phone for the long forms, so the whole of them is drawn.
    var size: CGSize {
        switch self {
        // All of it over the button at the bottom: what shows behind that one is not drawn the same every
        // time on CI.
        case .area:
            CGSize(width: 402, height: 1800)
        case .zone, .tag, .user, .schedule, .entitySettings, .flow, .energyBattery, .assistant, .general,
             .cloudSpeech, .setState, .actions, .labs:
            CGSize(width: 402, height: 1300)
        default:
            PanelSnapshotRenderer.phone
        }
    }

    // One switch from a form's name to its view.
    @MainActor
    @ViewBuilder
    func view() -> some View {
        Group {
            switch self {
            case .newArea:
                NavigationStack {
                    RegistriesAreaEditorPage(host: DashboardRegistriesPreviewHost(), areaId: nil)
                }
            case .area: RegistriesSnapshotPage.areaEditor.view()
            case .label: RegistriesSnapshotPage.labelEditorFailed.view()
            case .person: RegistriesSnapshotPage.personEditor.view()
            case .zone: RegistriesSnapshotPage.zoneEditor.view()
            case .tag: RegistriesSnapshotPage.tagEditor.view()
            case .user: RegistriesSnapshotPage.userDetails.view()
            case .device: RegistriesDialogsSnapshotPage.deviceEdit.view()
            case .schedule: RegistriesDialogsSnapshotPage.helperSchedule.view()
            case .entitySettings: RegistriesDialogsSnapshotPage.entitySettings.view()
            case .entityVoice: RegistriesDialogsSnapshotPage.entityVoice.view()
            case .flow: DashboardFlowSnapshotPage.form.view()
            case .flowMenu: DashboardFlowSnapshotPage.menu.view()
            case .flowDone: DashboardFlowSnapshotPage.createEntry.view()
            case .flowDevices: DashboardFlowSnapshotPage.addedDevices.view()
            case .dashboard: DashboardsSnapshotPage.detailEdit.view()
            case .resource: DashboardsSnapshotPage.resourceEdit.view()
            case .takeControl: DashboardsSnapshotPage.takeControl.view()
            case .energyBattery: DashboardsSnapshotPage.energyBattery.view()
            case .mfaSetup: DashboardsSnapshotPage.mfaSetup.view()
            case .assistant: DashboardVoiceSnapshotPage.editAssistant.view()
            case .backupKey: SystemPagesBackupSnapshotPage.downloadKey.view()
            case .setState: SystemPagesToolsSnapshotPage.setState.view()
            case .blueprintImport: DashboardAutomationsSnapshotPage.blueprintImport.view()
            case .general: SystemPagesCoreSnapshotPage.general.view()
            case .profile:
                DashboardEditProfileSheet(
                    host: DashboardRegistriesPreviewHost(),
                    user: ProfileUser(id: "preview-user", name: "Alex Johnson"),
                    onSave: {}
                )
            case .cloudSignIn: DashboardCloudSnapshotPage.login.view()
            case .cloudSpeech: DashboardCloudSnapshotPage.textToSpeech.view()
            case .backupLocations: SystemPagesBackupSnapshotPage.generateLocations.view()
            case .failedFlow: DashboardFlowSnapshotPage.failed.view()
            case .actions: SystemPagesToolsSnapshotPage.actions.view()
            case .energyIssues: DashboardsSnapshotPage.energyGas.view()
            case .labs: SystemPagesCoreSnapshotPage.labs.view()
            case .automationEditorSheet: DashboardAutomationsSnapshotPage.renameSheet.view()
            case .appRegistry: AppRegistryAddSheet { _ in nil }
            case .appUninstall: AppUninstallSheet(name: "Mosquitto broker") { _ in }
            }
        }
        .haComponentStyle(.platform)
    }
}
