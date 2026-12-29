import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.SystemPages.Machine

extension SystemPagesMachineStrings {
    /// The network's, storage's and hardware's pages' words in the user's language, from the app's translations.
    static var app: SystemPagesMachineStrings {
        var strings = SystemPagesMachineStrings()
        strings.hostnameTitle = FrontendStrings.uiPanelConfigNetworkSupervisorHostnameTitle
        strings.hostnameDescription = FrontendStrings.uiPanelConfigNetworkSupervisorHostnameDescription
        strings.hostnameFailed = FrontendStrings.uiPanelConfigNetworkSupervisorHostnameFailedToSetHostname
        strings.save = FrontendStrings.uiCommonSave
        strings.interfacesTitle = FrontendStrings.uiPanelConfigNetworkSupervisorTitle
        strings.interfaceConnectedTo = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigNetworkSupervisorConnectedTo,
            ["ssid": $0]
        ) }
        strings.interfaceScan = FrontendStrings.uiPanelConfigNetworkSupervisorScanAp
        strings.interfaceAccessPoints = FrontendStrings.uiPanelConfigNetworkSupervisorAccessPoints
        strings.interfaceReset = FrontendStrings.uiPanelConfigNetworkSupervisorReset
        strings.interfaceSignalStrength = FrontendStrings.uiPanelConfigNetworkSupervisorSignalStrength
        strings.interfaceAuthOpen = FrontendStrings.uiPanelConfigNetworkSupervisorOpen
        strings.interfaceAuthWEP = FrontendStrings.uiPanelConfigNetworkSupervisorWep
        strings.interfaceAuthWPA = FrontendStrings.uiPanelConfigNetworkSupervisorWpa
        strings.interfaceAuthWPA3 = FrontendStrings.uiPanelConfigNetworkSupervisorWpa3
        strings.interfaceWifi = FrontendStrings.uiPanelConfigNetworkSupervisorWifi
        strings.interfaceWifiPassword = FrontendStrings.uiPanelConfigNetworkSupervisorWifiPassword
        strings.interfaceWarning = FrontendStrings.uiPanelConfigNetworkSupervisorWarning
        strings.interfaceStatic = FrontendStrings.uiPanelConfigNetworkSupervisorStatic
        strings.interfaceAuto = FrontendStrings.uiPanelConfigNetworkSupervisorAuto
        strings.interfaceDisabled = FrontendStrings.uiPanelConfigNetworkSupervisorDisabled
        strings.interfaceIP = FrontendStrings.uiPanelConfigNetworkSupervisorIp
        strings.interfaceNetmask = FrontendStrings.uiPanelConfigNetworkSupervisorNetmask
        strings.interfacePrefix = FrontendStrings.uiPanelConfigNetworkSupervisorPrefix
        strings.interfaceAddAddress = FrontendStrings.uiPanelConfigNetworkSupervisorAddAddress
        strings.interfaceGateway = FrontendStrings.uiPanelConfigNetworkSupervisorGateway
        strings.interfaceDNSServer = FrontendStrings.uiPanelConfigNetworkSupervisorDnsServer
        strings.interfaceAddDNSServer = FrontendStrings.uiPanelConfigNetworkSupervisorAddDnsServer
        strings.interfaceCustomDNS = FrontendStrings.uiPanelConfigNetworkSupervisorCustomDns
        strings.interfaceFailedToChange = FrontendStrings.uiPanelConfigNetworkSupervisorFailedToChange
        strings.interfaceScanFailed = Words.interfaceScanFailed
        strings.delete = FrontendStrings.uiCommonDelete
        strings.urlDescription = FrontendStrings.uiPanelConfigUrlDescription
        strings.urlManageCloud = FrontendStrings.uiPanelConfigUrlManageHaCloud
        strings.urlGetCloud = FrontendStrings.uiPanelConfigUrlExternalGetHaCloud
        strings.urlStartTrial = FrontendStrings.uiPanelConfigCloudRegisterStartTrial
        strings.urlRemoteNotEnabled = FrontendStrings.uiPanelConfigUrlHaCloudRemoteNotEnabled
        strings.urlEnableRemote = FrontendStrings.uiCommonEnable
        strings.urlAutomaticDescription = FrontendStrings.uiPanelConfigUrlInternalUrlAutomaticDescription
        strings.urlHTTPSErrorTitle = FrontendStrings.uiPanelConfigUrlInternalUrlHttpsErrorTitle
        strings.urlHTTPSErrorDescription = FrontendStrings.uiPanelConfigUrlInternalUrlHttpsErrorDescription
        strings.urlInternalPlaceholder = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigUrlInternalUrlPlaceholder,
            ["protocol": $0, "port": $1]
        ) }
        strings.urlExternalPlaceholder = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigUrlExternalUrlPlaceholder,
            ["protocol": $0, "port": $1]
        ) }
        strings.urlInvalid = FrontendStrings.uiPanelConfigUrlInvalidUrl
        strings.urlShow = FrontendStrings.uiPanelConfigIntegrationsDisableShow
        strings.urlHide = FrontendStrings.uiCommonHide
        strings.copy = FrontendStrings.uiCommonCopy
        strings.httpTitle = FrontendStrings.uiPanelConfigNetworkHttpCaption
        strings.httpDescription = FrontendStrings.uiPanelConfigNetworkHttpDescription
        strings.httpSave = FrontendStrings.uiPanelConfigNetworkHttpSave
        strings.httpSaveNoChanges = FrontendStrings.uiPanelConfigNetworkHttpSaveNoChanges
        strings.httpSaveError = FrontendStrings.uiPanelConfigNetworkHttpSaveError
        strings.httpPortWarning = FrontendStrings.uiPanelConfigNetworkHttpPortWarning
        strings.httpServerHostWarning = FrontendStrings.uiPanelConfigNetworkHttpServerHostWarning
        strings.httpInvalidHost = FrontendStrings.uiPanelConfigNetworkHttpInvalidHost
        strings.httpInvalidNetwork = FrontendStrings.uiPanelConfigNetworkHttpInvalidNetwork
        strings.httpInvalidPort = FrontendStrings.uiPanelConfigNetworkHttpInvalidPort
        strings.httpInvalidLoginAttempts = FrontendStrings.uiPanelConfigNetworkHttpInvalidLoginAttemptsThreshold
        strings.httpRunningDefault = FrontendStrings.uiPanelConfigNetworkHttpRunningDefault
        strings.httpRunningDefaultLegacyPort = FrontendStrings.uiPanelConfigNetworkHttpRunningDefaultLegacyPort
        strings.httpRevertedNotConfirmed = FrontendStrings.uiPanelConfigNetworkHttpRevertedNotConfirmed
        strings.httpRevertedFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigNetworkHttpRevertedFailed,
            ["error": $0]
        ) }
        strings.httpRevertedAction = FrontendStrings.uiPanelConfigNetworkHttpRevertedAction
        strings.httpSaveConfirmTitle = FrontendStrings.uiPanelConfigNetworkHttpSaveConfirmTitle
        strings.httpSaveConfirmText = FrontendStrings.uiPanelConfigNetworkHttpSaveConfirmText
        strings.httpSaveConfirmAction = FrontendStrings.uiPanelConfigNetworkHttpSaveConfirmConfirm
        strings.httpRestartAddressTitle = FrontendStrings.uiPanelConfigNetworkHttpRestartAddressTitle
        strings.httpRestartAddressText = FrontendStrings.uiPanelConfigNetworkHttpRestartAddressText
        strings.httpRestartAddressNote = FrontendStrings.uiPanelConfigNetworkHttpRestartAddressNote
        strings.httpProfileModernV6 = FrontendStrings.uiPanelConfigNetworkHttpSslProfileModernV6
        strings.httpProfileModernV6Description = FrontendStrings.uiPanelConfigNetworkHttpSslProfileModernV6Description
        strings.httpProfileIntermediateV6 = FrontendStrings.uiPanelConfigNetworkHttpSslProfileIntermediateV6
        strings.httpProfileIntermediateV6Description = FrontendStrings
            .uiPanelConfigNetworkHttpSslProfileIntermediateV6Description
        strings.httpProfileModernV4 = FrontendStrings.uiPanelConfigNetworkHttpSslProfileModernV4
        strings.httpProfileModernV4Description = FrontendStrings.uiPanelConfigNetworkHttpSslProfileModernV4Description
        strings.httpProfileIntermediateV4 = FrontendStrings.uiPanelConfigNetworkHttpSslProfileIntermediateV4
        strings.httpProfileIntermediateV4Description = FrontendStrings
            .uiPanelConfigNetworkHttpSslProfileIntermediateV4Description
        strings.httpSectionSSL = FrontendStrings.uiPanelConfigNetworkHttpSectionsSsl
        strings.httpSectionReverseProxy = FrontendStrings.uiPanelConfigNetworkHttpSectionsReverseProxy
        strings.httpSectionIPBanning = FrontendStrings.uiPanelConfigNetworkHttpSectionsIpBanning
        strings.httpSectionAdvanced = FrontendStrings.uiPanelConfigNetworkHttpSectionsAdvanced
        strings.httpFieldServerPort = FrontendStrings.uiPanelConfigNetworkHttpFieldsServerPort
        strings.httpFieldServerHost = FrontendStrings.uiPanelConfigNetworkHttpFieldsServerHost
        strings.httpFieldSSLCertificate = FrontendStrings.uiPanelConfigNetworkHttpFieldsSslCertificate
        strings.httpFieldSSLKey = FrontendStrings.uiPanelConfigNetworkHttpFieldsSslKey
        strings.httpFieldSSLPeerCertificate = FrontendStrings.uiPanelConfigNetworkHttpFieldsSslPeerCertificate
        strings.httpFieldSSLPeerCertificateRemote = FrontendStrings
            .uiPanelConfigNetworkHttpFieldsSslPeerCertificateRemote
        strings.httpFieldSSLProfile = FrontendStrings.uiPanelConfigNetworkHttpFieldsSslProfile
        strings.httpFieldCORSAllowedOrigins = FrontendStrings.uiPanelConfigNetworkHttpFieldsCorsAllowedOrigins
        strings.httpFieldUseXForwardedFor = FrontendStrings.uiPanelConfigNetworkHttpFieldsUseXForwardedFor
        strings.httpFieldTrustedProxies = FrontendStrings.uiPanelConfigNetworkHttpFieldsTrustedProxies
        strings.httpFieldUseXFrameOptions = FrontendStrings.uiPanelConfigNetworkHttpFieldsUseXFrameOptions
        strings.httpFieldIPBanEnabled = FrontendStrings.uiPanelConfigNetworkHttpFieldsIpBanEnabled
        strings.httpFieldLoginAttemptsUnlimited = FrontendStrings.uiPanelConfigNetworkHttpFieldsLoginAttemptsUnlimited
        strings.httpFieldLoginAttemptsThreshold = FrontendStrings.uiPanelConfigNetworkHttpFieldsLoginAttemptsThreshold
        strings.httpHelperServerPort = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigNetworkHttpHelpersServerPort,
            ["port": $0]
        ) }
        strings.httpHelperServerHost = FrontendStrings.uiPanelConfigNetworkHttpHelpersServerHost
        strings.httpHelperSSLCertificate = FrontendStrings.uiPanelConfigNetworkHttpHelpersSslCertificate
        strings.httpHelperSSLKey = FrontendStrings.uiPanelConfigNetworkHttpHelpersSslKey
        strings.httpHelperSSLPeerCertificate = FrontendStrings.uiPanelConfigNetworkHttpHelpersSslPeerCertificate
        strings.httpHelperSSLPeerCertificateRemote = FrontendStrings
            .uiPanelConfigNetworkHttpHelpersSslPeerCertificateRemote
        strings.httpHelperSSLProfile = FrontendStrings.uiPanelConfigNetworkHttpHelpersSslProfile
        strings.httpHelperCORSAllowedOrigins = FrontendStrings.uiPanelConfigNetworkHttpHelpersCorsAllowedOrigins
        strings.httpHelperUseXForwardedFor = FrontendStrings.uiPanelConfigNetworkHttpHelpersUseXForwardedFor
        strings.httpHelperTrustedProxies = FrontendStrings.uiPanelConfigNetworkHttpHelpersTrustedProxies
        strings.httpHelperUseXFrameOptions = FrontendStrings.uiPanelConfigNetworkHttpHelpersUseXFrameOptions
        strings.httpHelperIPBanEnabled = FrontendStrings.uiPanelConfigNetworkHttpHelpersIpBanEnabled
        strings.httpHelperLoginAttemptsUnlimited = FrontendStrings.uiPanelConfigNetworkHttpHelpersLoginAttemptsUnlimited
        strings.httpHelperLoginAttemptsThreshold = FrontendStrings.uiPanelConfigNetworkHttpHelpersLoginAttemptsThreshold
        strings.httpPendingTitle = FrontendStrings.uiDialogsHttpPendingConfigTitle
        strings.httpPendingDescription = FrontendStrings.uiDialogsHttpPendingConfigDescription
        strings.httpPendingAutoRevert = { FrontendStrings.format(
            FrontendStrings.uiDialogsHttpPendingConfigAutoRevert,
            ["time": $0]
        ) }
        strings.httpPendingReverted = FrontendStrings.uiDialogsHttpPendingConfigReverted
        strings.httpPendingChangesLabel = FrontendStrings.uiDialogsHttpPendingConfigChangesLabel
        strings.httpPendingNotSet = FrontendStrings.uiDialogsHttpPendingConfigNotSet
        strings.httpPendingConfirm = FrontendStrings.uiDialogsHttpPendingConfigConfirm
        strings.httpPendingRevert = FrontendStrings.uiDialogsHttpPendingConfigRevert
        strings.httpPendingClose = FrontendStrings.uiDialogsHttpPendingConfigClose
        strings.httpPendingConfirmError = { FrontendStrings.format(
            FrontendStrings.uiDialogsHttpPendingConfigConfirmError,
            ["error": $0]
        ) }
        strings.httpPendingRevertError = { FrontendStrings.format(
            FrontendStrings.uiDialogsHttpPendingConfigRevertError,
            ["error": $0]
        ) }
        strings.yes = FrontendStrings.uiCommonYes
        strings.no = FrontendStrings.uiCommonNo
        strings.adapterAutoConfigureHint = FrontendStrings.uiPanelConfigNetworkAdapterAutoConfigureManualHint
        strings.adapterAdapter = FrontendStrings.uiPanelConfigNetworkAdapterAdapter
        strings.adapterDefault = FrontendStrings.uiCommonDefault
        strings.hardwareTitle = FrontendStrings.uiPanelConfigHardwareCaption
        strings.hardwareProcessor = FrontendStrings.uiPanelConfigHardwareProcessor
        strings.hardwareMemory = FrontendStrings.uiPanelConfigHardwareMemory
        strings.hardwareLoadingSystemData = FrontendStrings.uiPanelConfigHardwareLoadingSystemData
        strings.hardwareGeneric = FrontendStrings.uiPanelConfigHardwareGenericHardware
        strings.hardwareDocumentation = FrontendStrings.uiPanelConfigHardwareDocumentation
        strings.hardwareDocumentationDescription = FrontendStrings.uiPanelConfigHardwareDocumentationDescription
        strings.hardwareSystemHardware = FrontendStrings.uiPanelConfigHardwareSystemHardwareTitle
        strings.hardwareSearch = FrontendStrings.uiPanelConfigHardwareSystemHardwareSearch
        strings.hardwareFailedToGet = FrontendStrings.uiPanelConfigHardwareSystemHardwareFailedToGet
        strings.hardwareRestart = FrontendStrings.uiPanelConfigSystemDashboardRestartHomeassistant
        strings.mountsTitle = FrontendStrings.uiPanelConfigStorageNetworkMountsTitle
        strings.mountsReload = FrontendStrings.uiPanelConfigStorageNetworkMountsReload
        strings.mountsNone = FrontendStrings.uiPanelConfigStorageNetworkMountsNoMounts
        strings.mountUsages = [
            "backup": FrontendStrings.uiPanelConfigStorageNetworkMountsMountUsageBackup,
            "media": FrontendStrings.uiPanelConfigBackupOverviewProgressSegmentsMedia,
            "share": FrontendStrings.uiPanelConfigStorageNetworkMountsMountUsageShare,
        ]
        strings.mountTypes = [
            "nfs": FrontendStrings.uiPanelConfigStorageNetworkMountsMountTypeNfs,
            "cifs": FrontendStrings.uiPanelConfigStorageNetworkMountsMountTypeCifs,
            "disk": FrontendStrings.uiPanelConfigStorageNetworkMountsMountTypeDisk,
        ]
        strings.dataDiskTitle = FrontendStrings.uiPanelConfigStorageDatadiskTitle
        strings.dataDiskDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigStorageDatadiskDescription,
            ["current_path": $0, "time": $1]
        ) }
        strings.dataDiskExtra = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigStorageDatadiskExtraInformation,
            ["size": $0, "serial": $1]
        ) }
        strings.dataDiskSelect = FrontendStrings.uiPanelConfigStorageDatadiskSelectDevice
        strings.dataDiskNoDevicesTitle = FrontendStrings.uiPanelConfigStorageDatadiskNoDevicesTitle
        strings.dataDiskNoDevicesText = FrontendStrings.uiPanelConfigStorageDatadiskNoDevicesText
        strings.dataDiskMoving = FrontendStrings.uiPanelConfigStorageDatadiskMoving
        strings.dataDiskMovingDescription = FrontendStrings.uiPanelConfigStorageDatadiskMovingDesc
        strings.dataDiskFailed = FrontendStrings.uiPanelConfigStorageDatadiskFailedToMove
        strings.dataDiskMove = FrontendStrings.uiPanelConfigStorageDatadiskMove
        strings.menu = FrontendStrings.uiCommonMenu
        return strings
    }
}
