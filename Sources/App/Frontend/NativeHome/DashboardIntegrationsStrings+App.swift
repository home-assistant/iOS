import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Common

extension DashboardIntegrationsStrings {
    /// The connectivity list's and the integrations' panels' words in the user's language, from the
    /// app's translations, each protocol's among them. They are read once: there are over a
    /// thousand, and every page drawn asks for them.
    @MainActor static let app: DashboardIntegrationsStrings = translated()

    @MainActor
    private static func translated() -> DashboardIntegrationsStrings {
        let strings = DashboardIntegrationsStrings()
        strings.connectivityTitle = Words.connectivityTitle
        strings.connectivityDescription = Words.connectivityDescription
        strings.pageTitle = { value in
            switch value {
            case .matter: Words.PageTitle.matter
            case .zha: Words.PageTitle.zha
            case .zwaveJS: Words.PageTitle.zwaveJs
            case .knx: Words.PageTitle.knx
            case .lorawan: Words.PageTitle.lorawan
            case .mqtt: Words.PageTitle.mqtt
            case .thread: Words.PageTitle.thread
            case .bluetooth: Words.PageTitle.bluetooth
            case .serial: Words.PageTitle.serial
            case .modbus: Words.PageTitle.modbus
            case .infrared: Words.PageTitle.infrared
            case .radioFrequency: Words.PageTitle.radioFrequency
            case .insteon: Words.PageTitle.insteon
            case .tags: Words.PageTitle.tags
            }
        }
        strings.pageDescription = { value in
            switch value {
            case .matter: Words.PageDescription.matter
            case .zha: Words.PageDescription.zha
            case .zwaveJS: Words.PageDescription.zwaveJs
            case .knx: Words.PageDescription.knx
            case .lorawan: Words.PageDescription.lorawan
            case .mqtt: Words.PageDescription.mqtt
            case .thread: Words.PageDescription.thread
            case .bluetooth: Words.PageDescription.bluetooth
            case .serial: Words.PageDescription.serial
            case .modbus: Words.PageDescription.modbus
            case .infrared: Words.PageDescription.infrared
            case .radioFrequency: Words.PageDescription.radioFrequency
            case .insteon: Words.PageDescription.insteon
            case .tags: Words.PageDescription.tags
            }
        }
        strings.failedToLoad = Words.failedToLoad
        strings.yes = Words.yes
        strings.no = Words.no
        strings.save = Words.save
        strings.delete = Words.delete
        strings.remove = Words.remove
        strings.refresh = Words.refresh
        strings.continueLabel = Words.continueLabel
        strings.back = Words.back
        strings.next = Words.next
        strings.done = Words.done
        strings.copy = Words.copy
        strings.unknown = Words.unknown
        strings.search = Words.search
        strings.name = Words.name
        strings.menu = Words.menu
        strings.submit = Words.submit
        strings.and = Words.and
        strings.integrationPageOpenConfigPanel = { Words.integrationPageOpenConfigPanel($0) }
        strings.integrationPageAddDevice = Words.integrationPageAddDevice
        strings.configFlowMissingTitle = { Words.configFlowMissingTitle($0) }
        strings.configFlowMissingZwaveZigbee = { Words.configFlowMissingZwaveZigbee($0, $1, $2) }
        strings.configFlowMissingMatter = { Words.configFlowMissingMatter($0, $1, $2) }
        strings.configFlowSupportedHardware = Words.configFlowSupportedHardware
        strings.configFlowProceed = Words.configFlowProceed
        strings.zha = .app
        strings.zwaveJS = .app
        strings.matter = .app
        strings.thread = .app
        strings.bluetooth = .app
        strings.mqtt = .app
        strings.infrared = .app
        strings.radioFrequency = .app
        strings.modbus = .app
        return strings
    }
}
