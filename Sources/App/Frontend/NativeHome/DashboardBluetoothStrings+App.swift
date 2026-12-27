import HADashboardPanelsKit
import Shared

extension DashboardBluetoothStrings {
    /// The Bluetooth panel's words in the user's language, from the app's translations.
    static var app: DashboardBluetoothStrings {
        var strings = DashboardBluetoothStrings()
        strings.title = FrontendStrings.uiPanelConfigBluetoothTitle
        strings.adaptersCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothAdaptersCount,
            ["count": $0]
        ) }
        strings.connectionsCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothConnectionsCount,
            ["count": $0]
        ) }
        strings.advertisementsCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothAdvertisementsCount,
            ["count": $0]
        ) }
        strings.statusOnline = FrontendStrings.uiPanelConfigBluetoothStatusOnline
        strings.statusWarning = FrontendStrings.uiPanelConfigInfraredStatusWarning
        strings.statusOffline = FrontendStrings.uiPanelConfigBluetoothStatusOffline
        strings.connectionsSummary = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothConnectionsSummary,
            ["used": $0, "total": $1]
        ) }
        strings.adapterInfoTitle = FrontendStrings.uiPanelConfigBluetoothAdapterInfoTitle
        strings.myNetwork = FrontendStrings.uiPanelConfigBluetoothMyNetwork
        strings.showMap = FrontendStrings.uiPanelConfigMqttShowMap
        strings.advertisements = FrontendStrings.uiPanelConfigBluetoothNavigationAdvertisements
        strings.connections = FrontendStrings.uiPanelConfigModbusConnections
        strings.visualization = FrontendStrings.uiPanelConfigBluetoothNavigationVisualization
        strings.disabledByUser = FrontendStrings.uiPanelConfigBluetoothDisabledByUser
        strings.manageIntegration = FrontendStrings.uiPanelConfigBluetoothManageIntegration
        strings.optionFlow = FrontendStrings.uiPanelConfigBluetoothOptionFlow
        strings.sourceOptionFlow = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothSourceOptionFlow,
            ["integration": $0]
        ) }
        strings.noConnections = FrontendStrings.uiPanelConfigBluetoothNoConnections
        strings.activeConnections = FrontendStrings.uiPanelConfigBluetoothActiveConnections
        strings.noAdvertisementsFound = FrontendStrings.uiPanelConfigBluetoothNoAdvertisementsFound
        strings.noConnectionSlotAllocations = FrontendStrings.uiPanelConfigBluetoothNoConnectionSlotAllocations
        strings.noConnectionSlots = FrontendStrings.uiPanelConfigBluetoothNoConnectionSlots
        strings.noScannerStateAvailable = FrontendStrings.uiPanelConfigBluetoothNoScannerStateAvailable
        strings.scannerStateUnknown = FrontendStrings.uiPanelConfigBluetoothScannerStateUnknown
        strings.scanningModeNone = FrontendStrings.uiPanelConfigBluetoothScanningModeNone
        strings.scanningModeActive = FrontendStrings.uiPanelConfigBluetoothScanningModeActive
        strings.scanningModePassive = FrontendStrings.uiPanelConfigBluetoothScanningModePassive
        strings.scanningModeActiveLabel = FrontendStrings.uiPanelConfigBluetoothScanningModeActiveLabel
        strings.scanningModePassiveLabel = FrontendStrings.uiPanelConfigBluetoothScanningModePassiveLabel
        strings.scanningModeAutoWithCurrent = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothScanningModeAutoWithCurrent,
            ["current": $0]
        ) }
        strings.scanningModeNoneLabel = FrontendStrings.uiPanelConfigBluetoothScanningModeNoneLabel
        strings.scannerModeMismatch = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothScannerModeMismatch,
            ["name": $0, "requested": $1, "current": $2]
        ) }
        strings.scannerModeMismatchRemote = FrontendStrings.uiPanelConfigBluetoothScannerModeMismatchRemote
        strings.scannerModeMismatchUSB = FrontendStrings.uiPanelConfigBluetoothScannerModeMismatchUsb
        strings.scannerModeMismatchUART = FrontendStrings.uiPanelConfigBluetoothScannerModeMismatchUart
        strings.address = FrontendStrings.uiPanelConfigBluetoothAddress
        strings.name = FrontendStrings.uiPanelConfigBluetoothName
        strings.source = FrontendStrings.uiPanelConfigBluetoothSource
        strings.rssi = FrontendStrings.uiPanelConfigBluetoothRssi
        strings.sourceAddress = FrontendStrings.uiPanelConfigBluetoothSourceAddress
        strings.updated = FrontendStrings.uiPanelConfigBluetoothUpdated
        strings.device = FrontendStrings.uiPanelConfigBluetoothDevice
        strings.deviceInformation = FrontendStrings.uiPanelConfigBluetoothDeviceInformation
        strings.openDevice = FrontendStrings.uiPanelConfigBluetoothOpenDevice
        strings.advertisementData = FrontendStrings.uiPanelConfigBluetoothAdvertisementData
        strings.manufacturerData = FrontendStrings.uiPanelConfigBluetoothManufacturerData
        strings.serviceData = FrontendStrings.uiPanelConfigBluetoothServiceData
        strings.serviceUUIDs = FrontendStrings.uiPanelConfigBluetoothServiceUuids
        strings.rawAdvertisement = FrontendStrings.uiPanelConfigBluetoothRawAdvertisement
        strings.copyToClipboard = FrontendStrings.uiPanelConfigAutomationEditorCopyToClipboard
        strings.area = FrontendStrings.uiComponentsAreaPickerArea
        strings.scanners = FrontendStrings.uiPanelConfigBluetoothScanners
        strings.knownDevices = FrontendStrings.uiPanelConfigBluetoothKnownDevices
        strings.unknownDevices = FrontendStrings.uiPanelConfigBluetoothUnknownDevices
        strings.retry = FrontendStrings.uiCommonRetry
        strings.unknownError = FrontendStrings.uiCommonUnknownError
        strings.enable = FrontendStrings.uiCommonEnable
        strings.enableRestartConfirm = FrontendStrings.uiPanelConfigIntegrationsConfigEntryEnableRestartConfirm
        strings.enableError = FrontendStrings.uiPanelConfigIntegrationsConfigEntryDisableError
        strings.core = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelCore
        return strings
    }
}
