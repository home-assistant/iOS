import Foundation

/// Stable identifiers for the elements UI tests drive.
///
/// This file is compiled into both the app and the UI test bundle, so the tests never hardcode a
/// string the app can rename out from under them, and never depend on user-facing copy that
/// translation or a wording change would break.
enum AccessibilityIdentifier: String {
    case onboardingWelcomeContinue = "onboarding.welcome.continue"
    case onboardingServersManualEntry = "onboarding.servers.manualEntry"
    case onboardingManualEntryConnect = "onboarding.manualEntry.connect"
    case onboardingDeviceNameSave = "onboarding.deviceName.save"
    case onboardingLocalOnlyDisclaimerContinue = "onboarding.localOnlyDisclaimer.continue"
    case onboardingLocationShare = "onboarding.location.share"
    case onboardingLocationSkip = "onboarding.location.skip"
    case onboardingPrivacyLocationExactOption = "onboarding.privacy.location.option.exact"
    case onboardingPrivacyLocationZoneOnlyOption = "onboarding.privacy.location.option.zoneOnly"
    case onboardingPrivacyLocationNeverOption = "onboarding.privacy.location.option.never"
    case onboardingPrivacySensorsAllOption = "onboarding.privacy.sensors.option.all"
    case onboardingPrivacySensorsNoneOption = "onboarding.privacy.sensors.option.none"
    case onboardingPrivacyNext = "onboarding.privacy.next"
    case onboardingLocalAccessSecureOption = "onboarding.localAccess.option.secure"
    case onboardingLocalAccessLessSecureOption = "onboarding.localAccess.option.lessSecure"
    case onboardingLocalAccessNext = "onboarding.localAccess.next"
    case onboardingHomeNetworkNext = "onboarding.homeNetwork.next"
    case onboardingHomeNetworkBack = "onboarding.homeNetwork.back"
    case onboardingClientCertificateSelectFile = "onboarding.clientCertificate.selectFile"
    case onboardingServerIdentityAddSeparate = "onboarding.serverIdentity.addSeparate"
    case onboardingServerIdentityReplace = "onboarding.serverIdentity.replace"
    case onboardingServerIdentityWhy = "onboarding.serverIdentity.why"
    case connectionErrorClose = "connectionError.close"
    case frontendStandBy = "frontend.standBy"
    case notificationPermissionRequestPrimary = "notificationPermission.request.primary"
    case notificationPermissionRequestSecondary = "notificationPermission.request.secondary"
    case settingsList = "settings.list"
    case restoredRegistrationsNewDevice = "restoredRegistrations.newDevice"
    case restoredRegistrationsReplace = "restoredRegistrations.replace"
    case restoredRegistrationsNextContinue = "restoredRegistrations.next.continue"
    case loginCancel = "login.cancel"
    case loginBanner = "login.banner"
    case loginRefresh = "login.refresh"
    case settingsServerRow = "settings.servers.row"
    case settingsAlerts = "settings.alerts"
    case alertsServerBadge = "alerts.serverBadge"
    case settingsAddServer = "settings.servers.add"
    case connectionSettingsRegisterAsNewDevice = "connectionSettings.registerAsNewDevice"
    case connectionSettingsReplaceOldDevice = "connectionSettings.replaceOldDevice"
}
