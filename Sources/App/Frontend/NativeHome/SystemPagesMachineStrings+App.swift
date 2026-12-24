import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.SystemPages.Machine

extension SystemPagesMachineStrings {
    /// The network's, storage's and hardware's pages' words in the user's language, from the app's translations.
    static var app: SystemPagesMachineStrings {
        var strings = SystemPagesMachineStrings()
        strings.hostnameTitle = Words.hostnameTitle
        strings.hostnameDescription = Words.hostnameDescription
        strings.hostnameFailed = Words.hostnameFailed
        strings.save = Words.save
        strings.interfacesTitle = Words.interfacesTitle
        strings.interfaceConnectedTo = { Words.interfaceConnectedTo($0) }
        strings.interfaceScan = Words.interfaceScan
        strings.interfaceAccessPoints = Words.interfaceAccessPoints
        strings.interfaceReset = Words.interfaceReset
        strings.interfaceSignalStrength = Words.interfaceSignalStrength
        strings.interfaceAuthOpen = Words.interfaceAuthOpen
        strings.interfaceAuthWEP = Words.interfaceAuthWep
        strings.interfaceAuthWPA = Words.interfaceAuthWpa
        strings.interfaceAuthWPA3 = Words.interfaceAuthWpa3
        strings.interfaceWifi = Words.interfaceWifi
        strings.interfaceWifiPassword = Words.interfaceWifiPassword
        strings.interfaceWarning = Words.interfaceWarning
        strings.interfaceStatic = Words.interfaceStatic
        strings.interfaceAuto = Words.interfaceAuto
        strings.interfaceDisabled = Words.interfaceDisabled
        strings.interfaceIP = Words.interfaceIp
        strings.interfaceNetmask = Words.interfaceNetmask
        strings.interfacePrefix = Words.interfacePrefix
        strings.interfaceAddAddress = Words.interfaceAddAddress
        strings.interfaceGateway = Words.interfaceGateway
        strings.interfaceDNSServer = Words.interfaceDnsServer
        strings.interfaceAddDNSServer = Words.interfaceAddDnsServer
        strings.interfaceCustomDNS = Words.interfaceCustomDns
        strings.interfaceFailedToChange = Words.interfaceFailedToChange
        strings.interfaceScanFailed = Words.interfaceScanFailed
        strings.delete = Words.delete
        strings.urlDescription = Words.urlDescription
        strings.urlManageCloud = Words.urlManageCloud
        strings.urlGetCloud = Words.urlGetCloud
        strings.urlStartTrial = Words.urlStartTrial
        strings.urlRemoteNotEnabled = Words.urlRemoteNotEnabled
        strings.urlEnableRemote = Words.urlEnableRemote
        strings.urlAutomaticDescription = Words.urlAutomaticDescription
        strings.urlHTTPSErrorTitle = Words.urlHttpsErrorTitle
        strings.urlHTTPSErrorDescription = Words.urlHttpsErrorDescription
        strings.urlInternalPlaceholder = { Words.urlInternalPlaceholder($0, $1) }
        strings.urlExternalPlaceholder = { Words.urlExternalPlaceholder($0, $1) }
        strings.urlInvalid = Words.urlInvalid
        strings.urlShow = Words.urlShow
        strings.urlHide = Words.urlHide
        strings.copy = Words.copy
        strings.httpTitle = Words.httpTitle
        strings.httpDescription = Words.httpDescription
        strings.httpSave = Words.httpSave
        strings.httpSaveNoChanges = Words.httpSaveNoChanges
        strings.httpSaveError = Words.httpSaveError
        strings.httpPortWarning = Words.httpPortWarning
        strings.httpServerHostWarning = Words.httpServerHostWarning
        strings.httpInvalidHost = Words.httpInvalidHost
        strings.httpInvalidNetwork = Words.httpInvalidNetwork
        strings.httpInvalidPort = Words.httpInvalidPort
        strings.httpInvalidLoginAttempts = Words.httpInvalidLoginAttempts
        strings.httpRunningDefault = Words.httpRunningDefault
        strings.httpRunningDefaultLegacyPort = Words.httpRunningDefaultLegacyPort
        strings.httpRevertedNotConfirmed = Words.httpRevertedNotConfirmed
        strings.httpRevertedFailed = { Words.httpRevertedFailed($0) }
        strings.httpRevertedAction = Words.httpRevertedAction
        strings.httpSaveConfirmTitle = Words.httpSaveConfirmTitle
        strings.httpSaveConfirmText = Words.httpSaveConfirmText
        strings.httpSaveConfirmAction = Words.httpSaveConfirmAction
        strings.httpRestartAddressTitle = Words.httpRestartAddressTitle
        strings.httpRestartAddressText = Words.httpRestartAddressText
        strings.httpRestartAddressNote = Words.httpRestartAddressNote
        strings.httpProfileModernV6 = Words.httpProfileModernV6
        strings.httpProfileModernV6Description = Words.httpProfileModernV6Description
        strings.httpProfileIntermediateV6 = Words.httpProfileIntermediateV6
        strings.httpProfileIntermediateV6Description = Words.httpProfileIntermediateV6Description
        strings.httpProfileModernV4 = Words.httpProfileModernV4
        strings.httpProfileModernV4Description = Words.httpProfileModernV4Description
        strings.httpProfileIntermediateV4 = Words.httpProfileIntermediateV4
        strings.httpProfileIntermediateV4Description = Words.httpProfileIntermediateV4Description
        strings.httpSectionSSL = Words.httpSectionSsl
        strings.httpSectionReverseProxy = Words.httpSectionReverseProxy
        strings.httpSectionIPBanning = Words.httpSectionIpBanning
        strings.httpSectionAdvanced = Words.httpSectionAdvanced
        strings.httpFieldServerPort = Words.httpFieldServerPort
        strings.httpFieldServerHost = Words.httpFieldServerHost
        strings.httpFieldSSLCertificate = Words.httpFieldSslCertificate
        strings.httpFieldSSLKey = Words.httpFieldSslKey
        strings.httpFieldSSLPeerCertificate = Words.httpFieldSslPeerCertificate
        strings.httpFieldSSLPeerCertificateRemote = Words.httpFieldSslPeerCertificateRemote
        strings.httpFieldSSLProfile = Words.httpFieldSslProfile
        strings.httpFieldCORSAllowedOrigins = Words.httpFieldCorsAllowedOrigins
        strings.httpFieldUseXForwardedFor = Words.httpFieldUseXForwardedFor
        strings.httpFieldTrustedProxies = Words.httpFieldTrustedProxies
        strings.httpFieldUseXFrameOptions = Words.httpFieldUseXFrameOptions
        strings.httpFieldIPBanEnabled = Words.httpFieldIpBanEnabled
        strings.httpFieldLoginAttemptsUnlimited = Words.httpFieldLoginAttemptsUnlimited
        strings.httpFieldLoginAttemptsThreshold = Words.httpFieldLoginAttemptsThreshold
        strings.httpHelperServerPort = { Words.httpHelperServerPort($0) }
        strings.httpHelperServerHost = Words.httpHelperServerHost
        strings.httpHelperSSLCertificate = Words.httpHelperSslCertificate
        strings.httpHelperSSLKey = Words.httpHelperSslKey
        strings.httpHelperSSLPeerCertificate = Words.httpHelperSslPeerCertificate
        strings.httpHelperSSLPeerCertificateRemote = Words.httpHelperSslPeerCertificateRemote
        strings.httpHelperSSLProfile = Words.httpHelperSslProfile
        strings.httpHelperCORSAllowedOrigins = Words.httpHelperCorsAllowedOrigins
        strings.httpHelperUseXForwardedFor = Words.httpHelperUseXForwardedFor
        strings.httpHelperTrustedProxies = Words.httpHelperTrustedProxies
        strings.httpHelperUseXFrameOptions = Words.httpHelperUseXFrameOptions
        strings.httpHelperIPBanEnabled = Words.httpHelperIpBanEnabled
        strings.httpHelperLoginAttemptsUnlimited = Words.httpHelperLoginAttemptsUnlimited
        strings.httpHelperLoginAttemptsThreshold = Words.httpHelperLoginAttemptsThreshold
        strings.httpPendingTitle = Words.httpPendingTitle
        strings.httpPendingDescription = Words.httpPendingDescription
        strings.httpPendingAutoRevert = { Words.httpPendingAutoRevert($0) }
        strings.httpPendingReverted = Words.httpPendingReverted
        strings.httpPendingChangesLabel = Words.httpPendingChangesLabel
        strings.httpPendingNotSet = Words.httpPendingNotSet
        strings.httpPendingConfirm = Words.httpPendingConfirm
        strings.httpPendingRevert = Words.httpPendingRevert
        strings.httpPendingClose = Words.httpPendingClose
        strings.httpPendingConfirmError = { Words.httpPendingConfirmError($0) }
        strings.httpPendingRevertError = { Words.httpPendingRevertError($0) }
        strings.yes = Words.yes
        strings.no = Words.no
        strings.adapterAutoConfigureHint = Words.adapterAutoConfigureHint
        strings.adapterAdapter = Words.adapterAdapter
        strings.adapterDefault = Words.adapterDefault
        strings.hardwareTitle = Words.hardwareTitle
        strings.hardwareProcessor = Words.hardwareProcessor
        strings.hardwareMemory = Words.hardwareMemory
        strings.hardwareLoadingSystemData = Words.hardwareLoadingSystemData
        strings.hardwareGeneric = Words.hardwareGeneric
        strings.hardwareDocumentation = Words.hardwareDocumentation
        strings.hardwareDocumentationDescription = Words.hardwareDocumentationDescription
        strings.hardwareSystemHardware = Words.hardwareSystemHardware
        strings.hardwareSearch = Words.hardwareSearch
        strings.hardwareFailedToGet = Words.hardwareFailedToGet
        strings.hardwareRestart = Words.hardwareRestart
        strings.mountsTitle = Words.mountsTitle
        strings.mountsReload = Words.mountsReload
        strings.mountsNone = Words.mountsNone
        strings.mountUsages = [
            "backup": Words.MountUsages.backup,
            "media": Words.MountUsages.media,
            "share": Words.MountUsages.share,
        ]
        strings.mountTypes = [
            "nfs": Words.MountTypes.nfs,
            "cifs": Words.MountTypes.cifs,
            "disk": Words.MountTypes.disk,
        ]
        strings.dataDiskTitle = Words.dataDiskTitle
        strings.dataDiskDescription = { Words.dataDiskDescription($0, $1) }
        strings.dataDiskExtra = { Words.dataDiskExtra($0, $1) }
        strings.dataDiskSelect = Words.dataDiskSelect
        strings.dataDiskNoDevicesTitle = Words.dataDiskNoDevicesTitle
        strings.dataDiskNoDevicesText = Words.dataDiskNoDevicesText
        strings.dataDiskMoving = Words.dataDiskMoving
        strings.dataDiskMovingDescription = Words.dataDiskMovingDescription
        strings.dataDiskFailed = Words.dataDiskFailed
        strings.dataDiskMove = Words.dataDiskMove
        strings.menu = Words.menu
        return strings
    }
}
