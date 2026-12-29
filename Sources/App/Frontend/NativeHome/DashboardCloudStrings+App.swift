import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Voice.Cloud

extension DashboardCloudStrings {
    /// Home Assistant Cloud's pages' words in the user's language, from the app's translations.
    static var app: DashboardCloudStrings {
        var strings = DashboardCloudStrings()
        strings.title = FrontendStrings.uiPanelConfigCloudAccountOnboardingHaCloudTitle
        strings.cancel = FrontendStrings.uiCommonCancel
        strings.yes = FrontendStrings.uiCommonYes
        strings.no = FrontendStrings.uiCommonNo
        strings.disable = FrontendStrings.uiCommonDisable
        strings.ok = FrontendStrings.uiCommonOk
        strings.unknownError = FrontendStrings.uiCommonUnknownError
        strings.unknownErrorShort = FrontendStrings.uiCommonUnknownError
        strings.copied = FrontendStrings.uiCommonCopiedClipboard
        strings.copyLink = FrontendStrings.uiPanelConfigCommonCopyLink
        strings.learnMore = FrontendStrings.uiPanelConfigCommonLearnMore
        strings.saved = FrontendStrings.uiCommonSuccessfullySaved
        strings.errorTitle = FrontendStrings.uiPanelConfigCloudAccountOverviewError
        strings.heroTitle = FrontendStrings.uiPanelConfigCloudLoginHeroTitle
        strings.heroLead = FrontendStrings.uiPanelConfigCloudLoginHeroLead
        strings.featureTitle = { feature in
            switch feature {
            case .support: FrontendStrings.uiPanelConfigCloudLoginFeatureSupportTitle
            case .remote: FrontendStrings.uiPanelConfigCloudLoginFeatureRemoteTitle
            case .backup: FrontendStrings.uiPanelConfigCloudLoginFeatureBackupTitle
            case .voiceControl: FrontendStrings.uiPanelConfigCloudLoginFeatureVoiceControlTitle
            case .voiceQuality: FrontendStrings.uiPanelConfigCloudLoginFeatureVoiceQualityTitle
            case .companion: FrontendStrings.uiPanelConfigCloudLoginFeatureCompanionTitle
            }
        }
        strings.featureBody = { feature in
            switch feature {
            case .support: FrontendStrings.uiPanelConfigCloudLoginFeatureSupportBody
            case .remote: FrontendStrings.uiPanelConfigCloudLoginFeatureRemoteBody
            case .backup: FrontendStrings.uiPanelConfigCloudLoginFeatureBackupBody
            case .voiceControl: FrontendStrings.uiPanelConfigCloudLoginFeatureVoiceControlBody
            case .voiceQuality: FrontendStrings.uiPanelConfigCloudLoginFeatureVoiceQualityBody
            case .companion: FrontendStrings.uiPanelConfigCloudLoginFeatureCompanionBody
            }
        }
        strings.trialNote = FrontendStrings.uiPanelConfigCloudLoginTrialNote
        strings.partnerNote = FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudLoginPartnerNote,
            ["nabu_casa_link": "[Nabu Casa, Inc](https://www.nabucasa.com)"]
        )
        strings.signIn = FrontendStrings.uiPanelConfigCloudLoginSignIn
        strings.signInLead = FrontendStrings.uiPanelConfigCloudLoginSignInLead
        strings.email = FrontendStrings.uiPanelConfigCloudAccountEmail
        strings.emailError = FrontendStrings.uiPanelConfigCloudLoginEmailErrorMsg
        strings.password = FrontendStrings.uiPanelConfigCloudLoginPassword
        strings.passwordError = FrontendStrings.uiPanelConfigCloudLoginPasswordErrorMsg
        strings.totpTitle = FrontendStrings.uiPanelConfigCloudLoginTotpCodePromptTitle
        strings.totpCode = FrontendStrings.uiPanelConfigCloudLoginTotpCode
        strings.submit = FrontendStrings.uiCommonSubmit
        strings.forgotPassword = FrontendStrings.uiPanelConfigCloudLoginForgotPassword
        strings.passwordChangeRequired = FrontendStrings.uiPanelConfigCloudLoginAlertPasswordChangeRequired
        strings.loginError = { code in
            switch code {
            case .userNotConfirmed: FrontendStrings.uiPanelConfigCloudLoginAlertEmailConfirmNecessary
            case .mfaRequired: FrontendStrings.uiPanelConfigCloudLoginAlertMfaCodeRequired
            case .mfaExpiredOrNotStarted: FrontendStrings.uiPanelConfigCloudLoginAlertMfaExpiredOrNotStarted
            case .invalidTotpCode: FrontendStrings.uiPanelConfigCloudLoginAlertTotpCodeInvalid
            case .passwordChangeRequired: FrontendStrings.uiPanelConfigCloudLoginAlertPasswordChangeRequired
            case .alreadyConnected, .userNotFound, .unknown: FrontendStrings.uiPanelConfigDevicesUnknownError
            }
        }
        strings.alreadyConnectedHeading = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedHeading
        strings.alreadyConnectedDescription = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedDescription
        strings.alreadyConnectedOther = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedOtherHomeAssistant
        strings.alreadyConnectedName = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedInstanceName
        strings.alreadyConnectedVersion = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedInstanceVersion
        strings.alreadyConnectedIP = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedIpAddress
        strings.alreadyConnectedAt = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedConnectedAt
        strings.alreadyConnectedShowIP = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedObfuscatedIpShow
        strings.alreadyConnectedHideIP = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedObfuscatedIpHide
        strings.alreadyConnectedBackupsTitle = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedInfoBackupsTitle
        strings.alreadyConnectedBackupsText = FrontendStrings
            .uiPanelConfigCloudDialogAlreadyConnectedInfoBackupsDescription
        strings.alreadyConnectedLogInHere = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedLoginHere
        strings.forgotTitle = FrontendStrings.uiPanelConfigCloudForgotPasswordTitle
        strings.forgotSubtitle = FrontendStrings.uiPanelConfigCloudForgotPasswordSubtitle
        strings.forgotInstructions = FrontendStrings.uiPanelConfigCloudForgotPasswordInstructions
        strings.forgotSend = FrontendStrings.uiPanelConfigCloudForgotPasswordSendResetEmail
        strings.forgotCheckEmail = FrontendStrings.uiPanelConfigCloudForgotPasswordCheckYourEmail
        strings.registerHeadline = FrontendStrings.uiPanelConfigCloudRegisterHeadline
        strings.registerCreateAccount = FrontendStrings.uiPanelConfigCloudRegisterCreateAccount
        strings.registerInformation = FrontendStrings.uiPanelConfigCloudRegisterInformation
        strings.registerEmail = FrontendStrings.uiPanelConfigCloudRegisterEmailAddress
        strings.registerTerms = Words.registerTerms
        strings.registerStartTrial = FrontendStrings.uiPanelConfigCloudRegisterStartTrial
        strings.registerSignInInstead = FrontendStrings.uiPanelConfigCloudRegisterSignInInstead
        strings.registerCheckEmail = FrontendStrings.uiPanelConfigCloudRegisterCheckYourEmail
        strings.registerConfirmBody = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudRegisterConfirmEmailBody,
            ["email": $0]
        ) }
        strings.registerWaiting = FrontendStrings.uiPanelConfigCloudRegisterWaitingForConfirmation
        strings.registerChecking = FrontendStrings.uiPanelConfigCloudRegisterCheckingConfirmation
        strings.registerAutoLoginFailed = FrontendStrings.uiPanelConfigCloudRegisterAutoLoginFailed
        // The whole sentence, as a language can go on after the link, which is also a button under it.
        strings.registerNothingArrived = FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudRegisterNothingArrived,
            ["resend_link": FrontendStrings.uiPanelConfigCloudRegisterResendLink]
        )
        strings.registerResend = FrontendStrings.uiPanelConfigCloudRegisterResendLink
        strings.registerClickedConfirm = FrontendStrings.uiPanelConfigCloudRegisterClickedConfirm
        strings.registerVerificationSent = FrontendStrings.uiPanelConfigCloudRegisterVerificationEmailSent
        strings.thankYouTitle = FrontendStrings.uiPanelConfigCloudAccountThankYouTitle
        strings.thankYouNote = FrontendStrings.uiPanelConfigCloudAccountThankYouNote
        strings.fundingNote = FrontendStrings.uiPanelConfigCloudAccountFundingNote
        strings.gettingRenewalDate = FrontendStrings.uiPanelConfigCloudAccountGettingRenewalDate
        strings.showEmail = FrontendStrings.uiPanelConfigCloudAccountShowEmail
        strings.hideEmail = FrontendStrings.uiPanelConfigCloudAccountHideEmail
        strings.subscription = FrontendStrings.uiPanelConfigCloudAccountSubscription
        strings.subscriptionDetail = { state, date in
            switch state {
            case .subscribed: FrontendStrings.format(FrontendStrings.uiPanelConfigCloudAccountRenews, ["date": date])
            case .trial: FrontendStrings.format(FrontendStrings.uiPanelConfigCloudAccountTrialEnds, ["date": date])
            case .canceled: FrontendStrings.format(FrontendStrings.uiPanelConfigCloudAccountAccessEnds, ["date": date])
            case .expired: FrontendStrings.uiPanelConfigCloudAccountExpiredLabel
            case .unknown: FrontendStrings.uiPanelConfigCloudAccountStatusUnknown
            }
        }
        strings.subscriptionAlertTitle = { state in
            switch state {
            case .trial: FrontendStrings.uiPanelConfigCloudAccountOverviewTrialTitle
            case .canceled: FrontendStrings.uiPanelConfigCloudAccountOverviewCanceledTitle
            case .expired: FrontendStrings.uiPanelConfigCloudAccountOverviewExpiredTitle
            case .subscribed, .unknown: ""
            }
        }
        strings.subscriptionAlertText = { state, date in
            switch state {
            case .trial: FrontendStrings.uiPanelConfigCloudAccountOverviewTrialText
            case .canceled: FrontendStrings.format(
                    FrontendStrings.uiPanelConfigCloudAccountOverviewCanceledText,
                    ["date": date]
                )
            case .expired: FrontendStrings.uiPanelConfigCloudAccountOverviewExpiredText
            case .subscribed, .unknown: ""
            }
        }
        strings.subscriptionAlertAction = { state in
            switch state {
            case .trial: FrontendStrings.uiPanelConfigCloudAccountOverviewAddPayment
            case .canceled: FrontendStrings.uiPanelConfigCloudAccountOverviewResubscribe
            case .expired: FrontendStrings.uiPanelConfigCloudAccountOverviewRenew
            case .subscribed, .unknown: ""
            }
        }
        strings.featuresTitle = FrontendStrings.uiPanelConfigCloudAccountOverviewFeaturesTitle
        strings.featuresIntro = FrontendStrings.uiPanelConfigCloudAccountOverviewFeaturesIntro
        strings.featureRemote = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureRemote
        strings.featureBackups = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureBackups
        strings.featureVoice = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureVoice
        strings.featureVoiceSub = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureVoiceSub
        strings.featureCompanion = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureCompanion
        strings.featureCompanionSub = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureCompanionSub
        strings.featureAlexaGoogle = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureAlexaGoogle
        strings.assistantLinks = { links in
            switch links {
            case .both: FrontendStrings.uiPanelConfigCloudAccountOverviewAlexaGoogleBoth
            case .alexa: FrontendStrings.uiPanelConfigCloudAccountOverviewAlexaGoogleAlexa
            case .google: FrontendStrings.uiPanelConfigCloudAccountOverviewAlexaGoogleGoogle
            case .none: FrontendStrings.uiPanelConfigCloudAccountOverviewAlexaGoogleNone
            }
        }
        strings.featureCameras = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureCameras
        strings.featureWebhooks = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureWebhooks
        strings.webhooksActive = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudAccountOverviewWebhooksActive,
            ["count": $0]
        ) }
        strings.featureStatus = { status in
            switch status {
            case .on: FrontendStrings.uiPanelConfigCloudAccountOverviewOn
            case .off: FrontendStrings.uiPanelConfigCloudAccountOverviewOff
            case .inactive: FrontendStrings.uiPanelConfigCloudAccountOverviewInactive
            case .preparing: FrontendStrings.uiPanelConfigCloudAccountOverviewPreparing
            case .error: FrontendStrings.uiPanelConfigCloudAccountOverviewError
            }
        }
        strings.nabuCasaAccount = FrontendStrings.uiPanelConfigCloudAccountNabuCasaAccount
        strings.manageAccount = FrontendStrings.uiPanelConfigCloudAccountManageAccount
        strings.signOut = FrontendStrings.uiPanelConfigCloudAccountSignOut
        strings.signOutConfirm = FrontendStrings.uiPanelConfigCloudAccountSignOutConfirm
        strings.resetData = FrontendStrings.uiPanelConfigCloudAccountResetCloudData
        strings.resetDataConfirmTitle = FrontendStrings.uiPanelConfigCloudAccountResetDataConfirmTitle
        strings.resetDataConfirmText = FrontendStrings.uiPanelConfigCloudAccountResetDataConfirmText
        strings.reset = FrontendStrings.uiCommonReset
        strings.resetDataFailed = FrontendStrings.uiPanelConfigCloudAccountResetDataFailed
        strings.remoteTitle = FrontendStrings.uiPanelConfigCloudAccountOnboardingRemoteTitle
        strings.remoteReconnecting = FrontendStrings.uiPanelConfigCloudAccountRemoteReconnecting
        strings.remotePreparing = { status in
            switch status {
            case .error: FrontendStrings.uiPanelConfigCloudAccountRemoteCerificateError
            case .loading: FrontendStrings.uiPanelConfigCloudAccountRemoteCerificateLoading
            case .loaded: FrontendStrings.uiPanelConfigCloudAccountRemoteCerificateLoaded
            default: FrontendStrings.uiPanelConfigCloudAccountRemoteAccessIsBeingPrepared
            }
        }
        strings.remoteInfo = FrontendStrings.uiPanelConfigCloudAccountRemoteInfo
        strings.remoteWillBeAvailable = FrontendStrings.uiPanelConfigCloudAccountRemoteInfoInstanceWillBeAvailable
        strings.learnHowItWorks = FrontendStrings.uiPanelConfigCloudAccountRemoteLinkLearnHowItWorks
        strings.remoteSecurityOptions = FrontendStrings.uiPanelConfigCloudAccountRemoteSecurityOptions
        strings.remoteExternalActivation = FrontendStrings.uiPanelConfigCloudAccountRemoteExternalActivation
        strings.remoteExternalActivationSecondary = FrontendStrings
            .uiPanelConfigCloudAccountRemoteExternalActivationSecondary
        strings.remoteCertificateInfo = FrontendStrings.uiPanelConfigCloudAccountRemoteCertificateInfo
        strings.remoteCertificateExpire = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudAccountRemoteCertificateExpire,
            ["date": $0]
        ) }
        strings.remoteMoreInfo = FrontendStrings.uiPanelConfigCloudAccountRemoteMoreInfo
        strings.remoteTipCustomDomain = Words.remoteTipCustomDomain
        strings.showAddress = FrontendStrings.uiPanelConfigIntegrationsDisableShow
        strings.hideAddress = FrontendStrings.uiCommonHide
        strings.certificateInformation = FrontendStrings.uiPanelConfigCloudAccountRemoteCertificateInfo
        strings.certificateExpirationDate = FrontendStrings.uiPanelConfigCloudDialogCertificateCertificateExpirationDate
        strings.certificateAutoRenewed = FrontendStrings.uiPanelConfigCloudDialogCertificateWillBeAutoRenewed
        strings.certificateFingerprint = FrontendStrings.uiPanelConfigCloudDialogCertificateFingerprint
        strings.certificateAlternativeNames = FrontendStrings.uiPanelConfigCloudDialogCertificateAlternativeNames
        strings.close = FrontendStrings.uiPanelConfigCloudDialogAlreadyConnectedClose
        strings.ttsTitle = FrontendStrings.uiPanelConfigCloudAccountTtsTitle
        strings.assistCardTitle = FrontendStrings.uiPanelConfigCloudAccountAssistCardTitle
        strings.assistDescription = FrontendStrings.uiPanelConfigCloudAccountAssistDescription
        strings.assistConfigure = FrontendStrings.uiPanelConfigCloudAccountAssistConfigure
        strings.ttsDefaultLanguage = FrontendStrings.uiPanelConfigCloudAccountTtsDefaultLanguage
        strings.ttsDefaultLanguageDescription = FrontendStrings.uiPanelConfigCloudAccountTtsDefaultLanguageDescription
        strings.ttsDefaultVoice = FrontendStrings.uiPanelConfigCloudAccountTtsDefaultVoice
        strings.ttsDefaultVoiceDescription = FrontendStrings.uiPanelConfigCloudAccountTtsDefaultVoiceDescription
        strings.ttsSelectedVoiceId = FrontendStrings.uiComponentsMediaBrowserTtsSelectedVoiceId
        strings.ttsCopyVoiceId = FrontendStrings.uiComponentsMediaBrowserTtsCopyVoiceId
        strings.ttsTry = FrontendStrings.uiPanelConfigCloudAccountTtsTry
        strings.ttsUnableToSaveLanguage = Words.ttsUnableToSaveLanguage
        strings.ttsUnableToSaveVoice = Words.ttsUnableToSaveVoice
        strings.ttsTip = FrontendStrings.uiPanelConfigCloudAccountTtsTip
        strings.sttCardTitle = FrontendStrings.uiPanelConfigCloudAccountSttCardTitle
        strings.sttDescription = FrontendStrings.uiPanelConfigCloudAccountSttDescription
        strings.iceServersTitle = FrontendStrings.uiPanelConfigCloudAccountIceServersTitle
        strings.iceServersInfo = FrontendStrings.uiPanelConfigCloudAccountIceServersInfo
        strings.webhooksTitle = FrontendStrings.uiPanelConfigCloudAccountWebhooksTitle
        strings.webhooksInfo = FrontendStrings.uiPanelConfigCloudAccountWebhooksInfo
        strings.webhooksLoading = FrontendStrings.uiPanelConfigCloudAccountWebhooksLoading
        strings.webhooksNone = Words.webhooksNone
        strings.webhooksIntegrations = FrontendStrings.uiPanelConfigCloudAccountWebhooksNoHooksYetLinkIntegration
        strings.webhooksAutomation = FrontendStrings.uiPanelConfigCloudAccountWebhooksNoHooksYetLinkAutomation
        strings.webhooksLearnMore = FrontendStrings.uiPanelConfigCloudAccountWebhooksLinkLearnMore
        strings.webhooksManage = FrontendStrings.uiPanelConfigCloudAccountWebhooksManage
        strings.webhooksDisableError = FrontendStrings.uiPanelConfigCloudAccountWebhooksDisableHookErrorMsg
        strings.webhooksCompanionTitle = FrontendStrings.uiPanelConfigCloudAccountWebhooksCompanionTitle
        strings.webhooksCompanionInfo = FrontendStrings.uiPanelConfigCloudAccountWebhooksCompanionInfo
        strings.webhooksAboutTitle = FrontendStrings.uiPanelConfigCloudAccountWebhooksAboutTitle
        strings.webhooksAboutInfo = FrontendStrings.uiPanelConfigCloudAccountWebhooksAboutInfo
        strings.webhooksExamples = [
            FrontendStrings.uiPanelConfigCloudAccountWebhooksExampleCamera,
            FrontendStrings.uiPanelConfigCloudAccountWebhooksExampleLocation,
            FrontendStrings.uiPanelConfigCloudAccountWebhooksExampleIfttt,
            FrontendStrings.uiPanelConfigCloudAccountWebhooksExampleNfc,
            FrontendStrings.uiPanelConfigCloudAccountWebhooksExampleSms,
        ]
        strings.webhooksAboutNote = FrontendStrings.uiPanelConfigCloudAccountWebhooksAboutNote
        strings.cloudhookFor = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudDialogCloudhookWebhookFor,
            ["name": $0]
        ) }
        strings.cloudhookManaged = FrontendStrings.uiPanelConfigCloudDialogCloudhookManagedByIntegration
        strings.cloudhookDisableInfo = FrontendStrings.uiPanelConfigCloudDialogCloudhookInfoDisableWebhook
        strings.cloudhookDisableLink = FrontendStrings.uiPanelConfigCloudDialogCloudhookLinkDisableWebhook
        strings.cloudhookPublicURL = FrontendStrings.uiPanelConfigCloudDialogCloudhookPublicUrl
        strings.cloudhookDocumentation = FrontendStrings.uiPanelConfigCloudDialogCloudhookViewDocumentation
        strings.cloudhookDisableTitle = FrontendStrings.uiPanelConfigCloudDialogCloudhookConfirmDisableTitle
        strings.cloudhookDisableText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudDialogCloudhookConfirmDisableText,
            ["name": $0]
        ) }
        strings.companionTitle = FrontendStrings.uiPanelConfigCloudAccountCompanionTitle
        strings.companionConnectedTitle = FrontendStrings.uiPanelConfigCloudAccountCompanionConnectedTitle
        strings.companionConnectedIntro = FrontendStrings.uiPanelConfigCloudAccountCompanionConnectedIntro
        strings.companionBullets = [
            FrontendStrings.uiPanelConfigCloudAccountCompanionBulletSensors,
            FrontendStrings.uiPanelConfigCloudAccountCompanionBulletPresence,
            FrontendStrings.uiPanelConfigCloudAccountCompanionBulletAlerts,
            FrontendStrings.uiPanelConfigCloudAccountCompanionBulletSecure,
            FrontendStrings.uiPanelConfigCloudAccountCompanionBulletPush,
        ]
        strings.companionWebhookTitle = FrontendStrings.uiPanelConfigCloudAccountCompanionWebhookTitle
        strings.companionWebhookInfoOne = FrontendStrings.uiPanelConfigCloudAccountCompanionWebhookInfoOne
        strings.companionWebhookInfoTwo = FrontendStrings.uiPanelConfigCloudAccountCompanionWebhookInfoTwo
        strings.backupTitle = FrontendStrings.uiPanelConfigCloudAccountBackupTitle
        strings.backupCardTitle = FrontendStrings.uiPanelConfigCloudAccountBackupCardTitle
        strings.backupInfo = FrontendStrings.uiPanelConfigCloudAccountBackupCloudInfo
        strings.backupBullets = [
            FrontendStrings.uiPanelConfigCloudAccountBackupCloudInfoOneBackup,
            FrontendStrings.uiPanelConfigCloudAccountBackupCloudInfoSizeLimit,
            FrontendStrings.uiPanelConfigCloudAccountBackupCloudInfoEncrypted,
            FrontendStrings.uiPanelConfigCloudAccountBackupCloudInfoNoAccess,
        ]
        strings.backupStatusTitle = FrontendStrings.uiPanelConfigCloudAccountBackupStatusCardTitle
        strings.backupConfigure = FrontendStrings.uiPanelConfigCloudAccountBackupConfigure
        strings.alexaTitle = FrontendStrings.uiPanelConfigCloudAccountAlexaTitle
        strings.alexaInfo = FrontendStrings.uiPanelConfigCloudAccountAlexaInfo
        strings.alexaNotConfiguredTitle = FrontendStrings.uiPanelConfigCloudAccountAlexaNotConfiguredTitle
        strings.alexaNotConfiguredText = FrontendStrings.uiPanelConfigCloudAccountAlexaNotConfiguredText
        strings.alexaEnableSkill = FrontendStrings.uiPanelConfigCloudAccountAlexaEnableHaSkill
        strings.configDocumentation = FrontendStrings.uiPanelConfigCloudAccountGoogleConfigDocumentation
        strings.alexaExposeNewInfo = FrontendStrings.uiPanelConfigCloudAccountAlexaExposeNewEntitiesInfo
        strings.alexaStateReportingInfo = FrontendStrings.uiPanelConfigCloudAccountAlexaInfoStateReporting
        strings.stateReportingError = { isEnabling in
            FrontendStrings.format(FrontendStrings.uiPanelConfigCloudAccountAlexaStateReportingError, [
                "enable_disable": isEnabling
                    ? FrontendStrings.uiPanelConfigCloudAccountAlexaEnable
                    : FrontendStrings.uiPanelConfigCloudAccountAlexaDisable,
            ])
        }
        strings.googleTitle = FrontendStrings.uiPanelConfigCloudAccountGoogleTitle
        strings.googleInfo = FrontendStrings.uiPanelConfigCloudAccountGoogleInfo
        strings.googleNotConfiguredTitle = FrontendStrings.uiPanelConfigCloudAccountGoogleNotConfiguredTitle
        strings.googleNotConfiguredText = FrontendStrings.uiPanelConfigCloudAccountGoogleNotConfiguredText
        strings.googleSSLWarningTitle = FrontendStrings.uiPanelConfigCloudAccountGoogleHttpUseSslWarningTitle
        strings.googleSSLWarningText = FrontendStrings.uiPanelConfigCloudAccountGoogleHttpUseSslWarningText
        strings.exposeNewEntities = FrontendStrings.uiPanelConfigCloudAccountGoogleExposeNewEntities
        strings.googleExposeNewInfo = FrontendStrings.uiPanelConfigCloudAccountGoogleExposeNewEntitiesInfo
        strings.enableStateReporting = FrontendStrings.uiPanelConfigCloudAccountGoogleEnableStateReporting
        strings.googleStateReportingInfo = FrontendStrings.uiPanelConfigCloudAccountGoogleInfoStateReporting
        strings.googleSecurityDevices = FrontendStrings.uiPanelConfigCloudAccountGoogleSecurityDevices
        strings.googlePinInfo = FrontendStrings.uiPanelConfigCloudAccountGoogleEnterPinInfo
        strings.googleDevicesPin = FrontendStrings.uiPanelConfigCloudAccountGoogleDevicesPin
        strings.googlePinHint = FrontendStrings.uiPanelConfigCloudAccountGoogleEnterPinHint
        strings.googlePinError = FrontendStrings.uiPanelConfigCloudAccountGoogleEnterPinError
        strings.save = FrontendStrings.uiCommonSave
        strings.showEntities = FrontendStrings.uiPanelConfigCloudAccountGoogleShowEntities
        strings.exposedEntities = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudAccountGoogleExposedEntities,
            ["number": $0]
        ) }
        strings.manualConfig = FrontendStrings.uiPanelConfigCloudAccountGoogleManualConfig
        return strings
    }
}
