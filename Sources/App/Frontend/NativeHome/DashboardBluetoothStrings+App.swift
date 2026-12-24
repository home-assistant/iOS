import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Bluetooth

extension DashboardBluetoothStrings {
    /// The Bluetooth panel's words in the user's language, from the app's translations.
    static var app: DashboardBluetoothStrings {
        var strings = DashboardBluetoothStrings()
        strings.title = Words.title
        strings.adaptersCount = { $0 == 1 ? Words.AdaptersCount.one($0) : Words.AdaptersCount.other($0) }
        strings.connectionsCount = { $0 == 1 ? Words.ConnectionsCount.one($0) : Words.ConnectionsCount.other($0) }
        strings.advertisementsCount = { a0 in
            a0 == 1
                ? Words.AdvertisementsCount.one(a0)
                : Words.AdvertisementsCount.other(a0)
        }
        strings.statusOnline = Words.statusOnline
        strings.statusWarning = Words.statusWarning
        strings.statusOffline = Words.statusOffline
        strings.connectionsSummary = { Words.connectionsSummary($0, $1) }
        strings.adapterInfoTitle = Words.adapterInfoTitle
        strings.myNetwork = Words.myNetwork
        strings.showMap = Words.showMap
        strings.advertisements = Words.advertisements
        strings.connections = Words.connections
        strings.visualization = Words.visualization
        strings.disabledByUser = Words.disabledByUser
        strings.manageIntegration = Words.manageIntegration
        strings.optionFlow = Words.optionFlow
        strings.sourceOptionFlow = { Words.sourceOptionFlow($0) }
        strings.noConnections = Words.noConnections
        strings.activeConnections = Words.activeConnections
        strings.noAdvertisementsFound = Words.noAdvertisementsFound
        strings.noConnectionSlotAllocations = Words.noConnectionSlotAllocations
        strings.noConnectionSlots = Words.noConnectionSlots
        strings.noScannerStateAvailable = Words.noScannerStateAvailable
        strings.scannerStateUnknown = Words.scannerStateUnknown
        strings.scanningModeNone = Words.scanningModeNone
        strings.scanningModeActive = Words.scanningModeActive
        strings.scanningModePassive = Words.scanningModePassive
        strings.scanningModeActiveLabel = Words.scanningModeActiveLabel
        strings.scanningModePassiveLabel = Words.scanningModePassiveLabel
        strings.scanningModeAutoWithCurrent = { Words.scanningModeAutoWithCurrent($0) }
        strings.scanningModeNoneLabel = Words.scanningModeNoneLabel
        strings.scannerModeMismatch = { Words.scannerModeMismatch($0, $1, $2) }
        strings.scannerModeMismatchRemote = Words.scannerModeMismatchRemote
        strings.scannerModeMismatchUSB = Words.scannerModeMismatchUsb
        strings.scannerModeMismatchUART = Words.scannerModeMismatchUart
        strings.address = Words.address
        strings.name = Words.name
        strings.source = Words.source
        strings.rssi = Words.rssi
        strings.sourceAddress = Words.sourceAddress
        strings.updated = Words.updated
        strings.device = Words.device
        strings.deviceInformation = Words.deviceInformation
        strings.openDevice = Words.openDevice
        strings.advertisementData = Words.advertisementData
        strings.manufacturerData = Words.manufacturerData
        strings.serviceData = Words.serviceData
        strings.serviceUUIDs = Words.serviceUuiDs
        strings.rawAdvertisement = Words.rawAdvertisement
        strings.copyToClipboard = Words.copyToClipboard
        strings.area = Words.area
        strings.scanners = Words.scanners
        strings.knownDevices = Words.knownDevices
        strings.unknownDevices = Words.unknownDevices
        strings.retry = Words.retry
        strings.unknownError = Words.unknownError
        strings.enable = Words.enable
        strings.enableRestartConfirm = Words.enableRestartConfirm
        strings.enableError = Words.enableError
        strings.core = Words.core
        return strings
    }
}
