import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words Home Assistant Cloud's pages say in the app's language: in English each is the kit's own,
/// whatever it names or counts, so nothing the pages say changes with the translation's wiring.
struct DashboardCloudStringsAppTests {
    private static let app = DashboardCloudStrings.app
    private static let kit = DashboardCloudStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardCloudStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardCloudStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardCloudStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    /// Said in full, as some languages go on after the link: the kit's own stops where the link was.
    @Test func whatToDoWhenNothingArrivedIsAWholeSentence() {
        let sentence = Self.app.registerNothingArrived
        #expect(sentence == FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudRegisterNothingArrived,
            ["resend_link": Self.app.registerResend]
        ))
        #expect(sentence.contains(Self.app.registerResend))
        #expect(!sentence.contains("{"))
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.title, "title")
        same(\.cancel, "cancel")
        same(\.yes, "yes")
        same(\.no, "no")
        same(\.disable, "disable")
        same(\.ok, "ok")
        same(\.unknownError, "unknownError")
        same(\.unknownErrorShort, "unknownErrorShort")
        same(\.copied, "copied")
        same(\.copyLink, "copyLink")
        same(\.learnMore, "learnMore")
        same(\.saved, "saved")
        same(\.errorTitle, "errorTitle")
        same(\.heroTitle, "heroTitle")
        same(\.heroLead, "heroLead")
        for value in CloudStartFeature.allCases {
            same(\.featureTitle, value, "featureTitle")
        }
        for value in CloudStartFeature.allCases {
            same(\.featureBody, value, "featureBody")
        }
        same(\.trialNote, "trialNote")
        same(\.partnerNote, "partnerNote")
        same(\.signIn, "signIn")
        same(\.signInLead, "signInLead")
        same(\.email, "email")
        same(\.emailError, "emailError")
        same(\.password, "password")
        same(\.passwordError, "passwordError")
        same(\.totpTitle, "totpTitle")
        same(\.totpCode, "totpCode")
        same(\.submit, "submit")
        same(\.forgotPassword, "forgotPassword")
        same(\.passwordChangeRequired, "passwordChangeRequired")
        for value in CloudLoginErrorCode.allCases {
            same(\.loginError, value, "loginError")
        }
        same(\.alreadyConnectedHeading, "alreadyConnectedHeading")
        // The kit starts a paragraph where the frontend has only two spaces.
        let connected = Self.kit.alreadyConnectedDescription.replacingOccurrences(of: "\n\n", with: "  ")
        #expect(Self.app.alreadyConnectedDescription == connected)
        same(\.alreadyConnectedOther, "alreadyConnectedOther")
        same(\.alreadyConnectedName, "alreadyConnectedName")
        same(\.alreadyConnectedVersion, "alreadyConnectedVersion")
        same(\.alreadyConnectedIP, "alreadyConnectedIP")
        same(\.alreadyConnectedAt, "alreadyConnectedAt")
        same(\.alreadyConnectedShowIP, "alreadyConnectedShowIP")
        same(\.alreadyConnectedHideIP, "alreadyConnectedHideIP")
    }

    @Test func theWordsAreTheKitsInEnglish2() {
        same(\.alreadyConnectedBackupsTitle, "alreadyConnectedBackupsTitle")
        same(\.alreadyConnectedBackupsText, "alreadyConnectedBackupsText")
        same(\.alreadyConnectedLogInHere, "alreadyConnectedLogInHere")
        same(\.forgotTitle, "forgotTitle")
        same(\.forgotSubtitle, "forgotSubtitle")
        same(\.forgotInstructions, "forgotInstructions")
        same(\.forgotSend, "forgotSend")
        same(\.forgotCheckEmail, "forgotCheckEmail")
        same(\.registerHeadline, "registerHeadline")
        same(\.registerCreateAccount, "registerCreateAccount")
        same(\.registerInformation, "registerInformation")
        same(\.registerEmail, "registerEmail")
        same(\.registerTerms, "registerTerms")
        same(\.registerStartTrial, "registerStartTrial")
        same(\.registerSignInInstead, "registerSignInInstead")
        same(\.registerCheckEmail, "registerCheckEmail")
        same(\.registerConfirmBody, "Alpha", "registerConfirmBody")
        same(\.registerWaiting, "registerWaiting")
        same(\.registerChecking, "registerChecking")
        same(\.registerAutoLoginFailed, "registerAutoLoginFailed")
        same(\.registerResend, "registerResend")
        same(\.registerClickedConfirm, "registerClickedConfirm")
        same(\.registerVerificationSent, "registerVerificationSent")
        same(\.thankYouTitle, "thankYouTitle")
        same(\.thankYouNote, "thankYouNote")
        same(\.fundingNote, "fundingNote")
        same(\.gettingRenewalDate, "gettingRenewalDate")
        same(\.showEmail, "showEmail")
        same(\.hideEmail, "hideEmail")
        same(\.subscription, "subscription")
        for value in CloudAccountState.allCases {
            same(\.subscriptionDetail, value, "Alpha", "subscriptionDetail")
        }
        for value in CloudAccountState.allCases {
            same(\.subscriptionAlertTitle, value, "subscriptionAlertTitle")
        }
        for value in CloudAccountState.allCases {
            same(\.subscriptionAlertText, value, "Alpha", "subscriptionAlertText")
        }
        for value in CloudAccountState.allCases {
            same(\.subscriptionAlertAction, value, "subscriptionAlertAction")
        }
        same(\.featuresTitle, "featuresTitle")
        same(\.featuresIntro, "featuresIntro")
        same(\.featureRemote, "featureRemote")
        same(\.featureBackups, "featureBackups")
        same(\.featureVoice, "featureVoice")
    }

    @Test func theWordsAreTheKitsInEnglish3() {
        same(\.featureVoiceSub, "featureVoiceSub")
        same(\.featureCompanion, "featureCompanion")
        same(\.featureCompanionSub, "featureCompanionSub")
        same(\.featureAlexaGoogle, "featureAlexaGoogle")
        for value in CloudAssistantLinks.allCases {
            same(\.assistantLinks, value, "assistantLinks")
        }
        same(\.featureCameras, "featureCameras")
        same(\.featureWebhooks, "featureWebhooks")
        same(\.webhooksActive, 0, "webhooksActive")
        same(\.webhooksActive, 1, "webhooksActive")
        same(\.webhooksActive, 2, "webhooksActive")
        same(\.webhooksActive, 7, "webhooksActive")
        for value in CloudFeatureStatus.allCases {
            same(\.featureStatus, value, "featureStatus")
        }
        same(\.nabuCasaAccount, "nabuCasaAccount")
        same(\.manageAccount, "manageAccount")
        same(\.signOut, "signOut")
        same(\.signOutConfirm, "signOutConfirm")
        same(\.resetData, "resetData")
        same(\.resetDataConfirmTitle, "resetDataConfirmTitle")
        same(\.resetDataConfirmText, "resetDataConfirmText")
        same(\.reset, "reset")
        same(\.resetDataFailed, "resetDataFailed")
        same(\.remoteTitle, "remoteTitle")
        same(\.remoteReconnecting, "remoteReconnecting")
        for value in [CloudCertificateStatus?.none] + CloudCertificateStatus.allCases.map(Optional.some) {
            same(\.remotePreparing, value, "remotePreparing")
        }
        same(\.remoteInfo, "remoteInfo")
        same(\.remoteWillBeAvailable, "remoteWillBeAvailable")
        same(\.learnHowItWorks, "learnHowItWorks")
        same(\.remoteSecurityOptions, "remoteSecurityOptions")
        same(\.remoteExternalActivation, "remoteExternalActivation")
        same(\.remoteExternalActivationSecondary, "remoteExternalActivationSecondary")
        same(\.remoteCertificateInfo, "remoteCertificateInfo")
        same(\.remoteCertificateExpire, "Alpha", "remoteCertificateExpire")
        same(\.remoteMoreInfo, "remoteMoreInfo")
        same(\.remoteTipCustomDomain, "remoteTipCustomDomain")
        same(\.showAddress, "showAddress")
        same(\.hideAddress, "hideAddress")
        same(\.certificateInformation, "certificateInformation")
        same(\.certificateExpirationDate, "certificateExpirationDate")
        same(\.certificateAutoRenewed, "certificateAutoRenewed")
        same(\.certificateFingerprint, "certificateFingerprint")
    }

    @Test func theWordsAreTheKitsInEnglish4() {
        same(\.certificateAlternativeNames, "certificateAlternativeNames")
        same(\.close, "close")
        same(\.ttsTitle, "ttsTitle")
        same(\.assistCardTitle, "assistCardTitle")
        same(\.assistDescription, "assistDescription")
        same(\.assistConfigure, "assistConfigure")
        same(\.ttsDefaultLanguage, "ttsDefaultLanguage")
        same(\.ttsDefaultLanguageDescription, "ttsDefaultLanguageDescription")
        same(\.ttsDefaultVoice, "ttsDefaultVoice")
        same(\.ttsDefaultVoiceDescription, "ttsDefaultVoiceDescription")
        same(\.ttsSelectedVoiceId, "ttsSelectedVoiceId")
        same(\.ttsCopyVoiceId, "ttsCopyVoiceId")
        same(\.ttsTry, "ttsTry")
        same(\.ttsUnableToSaveLanguage, "ttsUnableToSaveLanguage")
        same(\.ttsUnableToSaveVoice, "ttsUnableToSaveVoice")
        same(\.ttsTip, "ttsTip")
        same(\.sttCardTitle, "sttCardTitle")
        same(\.sttDescription, "sttDescription")
        same(\.iceServersTitle, "iceServersTitle")
        same(\.iceServersInfo, "iceServersInfo")
        same(\.webhooksTitle, "webhooksTitle")
        same(\.webhooksInfo, "webhooksInfo")
        same(\.webhooksLoading, "webhooksLoading")
        same(\.webhooksNone, "webhooksNone")
        same(\.webhooksIntegrations, "webhooksIntegrations")
        same(\.webhooksAutomation, "webhooksAutomation")
        same(\.webhooksLearnMore, "webhooksLearnMore")
        same(\.webhooksManage, "webhooksManage")
        same(\.webhooksDisableError, "webhooksDisableError")
        same(\.webhooksCompanionTitle, "webhooksCompanionTitle")
        same(\.webhooksCompanionInfo, "webhooksCompanionInfo")
        same(\.webhooksAboutTitle, "webhooksAboutTitle")
        same(\.webhooksAboutInfo, "webhooksAboutInfo")
        #expect(Self.app[keyPath: \.webhooksExamples] == Self.kit[keyPath: \.webhooksExamples])
        same(\.webhooksAboutNote, "webhooksAboutNote")
        same(\.cloudhookFor, "Alpha", "cloudhookFor")
        same(\.cloudhookManaged, "cloudhookManaged")
        same(\.cloudhookDisableInfo, "cloudhookDisableInfo")
        same(\.cloudhookDisableLink, "cloudhookDisableLink")
        same(\.cloudhookPublicURL, "cloudhookPublicURL")
    }

    @Test func theWordsAreTheKitsInEnglish5() {
        same(\.cloudhookDocumentation, "cloudhookDocumentation")
        same(\.cloudhookDisableTitle, "cloudhookDisableTitle")
        same(\.cloudhookDisableText, "Alpha", "cloudhookDisableText")
        same(\.companionTitle, "companionTitle")
        same(\.companionConnectedTitle, "companionConnectedTitle")
        same(\.companionConnectedIntro, "companionConnectedIntro")
        #expect(Self.app[keyPath: \.companionBullets] == Self.kit[keyPath: \.companionBullets])
        same(\.companionWebhookTitle, "companionWebhookTitle")
        same(\.companionWebhookInfoOne, "companionWebhookInfoOne")
        same(\.companionWebhookInfoTwo, "companionWebhookInfoTwo")
        same(\.backupTitle, "backupTitle")
        same(\.backupCardTitle, "backupCardTitle")
        same(\.backupInfo, "backupInfo")
        #expect(Self.app[keyPath: \.backupBullets] == Self.kit[keyPath: \.backupBullets])
        same(\.backupStatusTitle, "backupStatusTitle")
        same(\.backupConfigure, "backupConfigure")
        same(\.alexaTitle, "alexaTitle")
        same(\.alexaInfo, "alexaInfo")
        same(\.alexaNotConfiguredTitle, "alexaNotConfiguredTitle")
        same(\.alexaNotConfiguredText, "alexaNotConfiguredText")
        same(\.alexaEnableSkill, "alexaEnableSkill")
        same(\.configDocumentation, "configDocumentation")
        same(\.alexaExposeNewInfo, "alexaExposeNewInfo")
        same(\.alexaStateReportingInfo, "alexaStateReportingInfo")
        same(\.stateReportingError, true, "stateReportingError")
        same(\.stateReportingError, false, "stateReportingError")
        same(\.googleTitle, "googleTitle")
        same(\.googleInfo, "googleInfo")
        same(\.googleNotConfiguredTitle, "googleNotConfiguredTitle")
        same(\.googleNotConfiguredText, "googleNotConfiguredText")
        same(\.googleSSLWarningTitle, "googleSSLWarningTitle")
        same(\.googleSSLWarningText, "googleSSLWarningText")
        same(\.exposeNewEntities, "exposeNewEntities")
        same(\.googleExposeNewInfo, "googleExposeNewInfo")
        same(\.enableStateReporting, "enableStateReporting")
        same(\.googleStateReportingInfo, "googleStateReportingInfo")
        same(\.googleSecurityDevices, "googleSecurityDevices")
        same(\.googlePinInfo, "googlePinInfo")
        same(\.googleDevicesPin, "googleDevicesPin")
        same(\.googlePinHint, "googlePinHint")
    }

    @Test func theWordsAreTheKitsInEnglish6() {
        same(\.googlePinError, "googlePinError")
        same(\.save, "save")
        same(\.showEntities, "showEntities")
        same(\.exposedEntities, 0, "exposedEntities")
        same(\.exposedEntities, 1, "exposedEntities")
        same(\.exposedEntities, 2, "exposedEntities")
        same(\.exposedEntities, 7, "exposedEntities")
        same(\.manualConfig, "manualConfig")
    }
}
