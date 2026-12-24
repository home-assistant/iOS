import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Voice.Cloud

extension DashboardCloudStrings {
    /// Home Assistant Cloud's pages' words in the user's language, from the app's translations.
    static var app: DashboardCloudStrings {
        var strings = DashboardCloudStrings()
        strings.title = Words.title
        strings.cancel = Words.cancel
        strings.yes = Words.yes
        strings.no = Words.no
        strings.disable = Words.disable
        strings.ok = Words.ok
        strings.unknownError = Words.unknownError
        strings.unknownErrorShort = Words.unknownErrorShort
        strings.copied = Words.copied
        strings.copyLink = Words.copyLink
        strings.learnMore = Words.learnMore
        strings.saved = Words.saved
        strings.errorTitle = Words.errorTitle
        strings.heroTitle = Words.heroTitle
        strings.heroLead = Words.heroLead
        strings.featureTitle = { feature in
            switch feature {
            case .support: Words.FeatureTitle.support
            case .remote: Words.FeatureTitle.remote
            case .backup: Words.FeatureTitle.backup
            case .voiceControl: Words.FeatureTitle.voiceControl
            case .voiceQuality: Words.FeatureTitle.voiceQuality
            case .companion: Words.FeatureTitle.companion
            }
        }
        strings.featureBody = { feature in
            switch feature {
            case .support: Words.FeatureBody.support
            case .remote: Words.FeatureBody.remote
            case .backup: Words.FeatureBody.backup
            case .voiceControl: Words.FeatureBody.voiceControl
            case .voiceQuality: Words.FeatureBody.voiceQuality
            case .companion: Words.FeatureBody.companion
            }
        }
        strings.trialNote = Words.trialNote
        strings.partnerNote = Words.partnerNote
        strings.signIn = Words.signIn
        strings.signInLead = Words.signInLead
        strings.email = Words.email
        strings.emailError = Words.emailError
        strings.password = Words.password
        strings.passwordError = Words.passwordError
        strings.totpTitle = Words.totpTitle
        strings.totpCode = Words.totpCode
        strings.submit = Words.submit
        strings.forgotPassword = Words.forgotPassword
        strings.passwordChangeRequired = Words.passwordChangeRequired
        strings.loginError = { code in
            switch code {
            case .userNotConfirmed: Words.LoginError.userNotConfirmed
            case .mfaRequired: Words.LoginError.mfaRequired
            case .mfaExpiredOrNotStarted: Words.LoginError.mfaExpiredOrNotStarted
            case .invalidTotpCode: Words.LoginError.invalidTotpCode
            case .passwordChangeRequired: Words.LoginError.passwordChangeRequired
            case .alreadyConnected, .userNotFound, .unknown: Words.LoginError.unknown
            }
        }
        strings.alreadyConnectedHeading = Words.alreadyConnectedHeading
        strings.alreadyConnectedDescription = Words.alreadyConnectedDescription
        strings.alreadyConnectedOther = Words.alreadyConnectedOther
        strings.alreadyConnectedName = Words.alreadyConnectedName
        strings.alreadyConnectedVersion = Words.alreadyConnectedVersion
        strings.alreadyConnectedIP = Words.alreadyConnectedIp
        strings.alreadyConnectedAt = Words.alreadyConnectedAt
        strings.alreadyConnectedShowIP = Words.alreadyConnectedShowIp
        strings.alreadyConnectedHideIP = Words.alreadyConnectedHideIp
        strings.alreadyConnectedBackupsTitle = Words.alreadyConnectedBackupsTitle
        strings.alreadyConnectedBackupsText = Words.alreadyConnectedBackupsText
        strings.alreadyConnectedLogInHere = Words.alreadyConnectedLogInHere
        strings.forgotTitle = Words.forgotTitle
        strings.forgotSubtitle = Words.forgotSubtitle
        strings.forgotInstructions = Words.forgotInstructions
        strings.forgotSend = Words.forgotSend
        strings.forgotCheckEmail = Words.forgotCheckEmail
        strings.registerHeadline = Words.registerHeadline
        strings.registerCreateAccount = Words.registerCreateAccount
        strings.registerInformation = Words.registerInformation
        strings.registerEmail = Words.registerEmail
        strings.registerTerms = Words.registerTerms
        strings.registerStartTrial = Words.registerStartTrial
        strings.registerSignInInstead = Words.registerSignInInstead
        strings.registerCheckEmail = Words.registerCheckEmail
        strings.registerConfirmBody = { Words.registerConfirmBody($0) }
        strings.registerWaiting = Words.registerWaiting
        strings.registerChecking = Words.registerChecking
        strings.registerAutoLoginFailed = Words.registerAutoLoginFailed
        strings.registerNothingArrived = Words.registerNothingArrived
        strings.registerResend = Words.registerResend
        strings.registerClickedConfirm = Words.registerClickedConfirm
        strings.registerVerificationSent = Words.registerVerificationSent
        strings.thankYouTitle = Words.thankYouTitle
        strings.thankYouNote = Words.thankYouNote
        strings.fundingNote = Words.fundingNote
        strings.gettingRenewalDate = Words.gettingRenewalDate
        strings.showEmail = Words.showEmail
        strings.hideEmail = Words.hideEmail
        strings.subscription = Words.subscription
        strings.subscriptionDetail = { state, date in
            switch state {
            case .subscribed: Words.SubscriptionDetail.subscribed(date)
            case .trial: Words.SubscriptionDetail.trial(date)
            case .canceled: Words.SubscriptionDetail.canceled(date)
            case .expired: Words.SubscriptionDetail.expired
            case .unknown: Words.SubscriptionDetail.unknown
            }
        }
        strings.subscriptionAlertTitle = { state in
            switch state {
            case .trial: Words.SubscriptionAlertTitle.trial
            case .canceled: Words.SubscriptionAlertTitle.canceled
            case .expired: Words.SubscriptionAlertTitle.expired
            case .subscribed, .unknown: ""
            }
        }
        strings.subscriptionAlertText = { state, date in
            switch state {
            case .trial: Words.SubscriptionAlertText.trial
            case .canceled: Words.SubscriptionAlertText.canceled(date)
            case .expired: Words.SubscriptionAlertText.expired
            case .subscribed, .unknown: ""
            }
        }
        strings.subscriptionAlertAction = { state in
            switch state {
            case .trial: Words.SubscriptionAlertAction.trial
            case .canceled: Words.SubscriptionAlertAction.canceled
            case .expired: Words.SubscriptionAlertAction.expired
            case .subscribed, .unknown: ""
            }
        }
        strings.featuresTitle = Words.featuresTitle
        strings.featuresIntro = Words.featuresIntro
        strings.featureRemote = Words.featureRemote
        strings.featureBackups = Words.featureBackups
        strings.featureVoice = Words.featureVoice
        strings.featureVoiceSub = Words.featureVoiceSub
        strings.featureCompanion = Words.featureCompanion
        strings.featureCompanionSub = Words.featureCompanionSub
        strings.featureAlexaGoogle = Words.featureAlexaGoogle
        strings.assistantLinks = { links in
            switch links {
            case .both: Words.AssistantLinks.both
            case .alexa: Words.AssistantLinks.alexa
            case .google: Words.AssistantLinks.google
            case .none: Words.AssistantLinks.none
            }
        }
        strings.featureCameras = Words.featureCameras
        strings.featureWebhooks = Words.featureWebhooks
        strings.webhooksActive = { Words.webhooksActive($0) }
        strings.featureStatus = { status in
            switch status {
            case .on: Words.FeatureStatus.on
            case .off: Words.FeatureStatus.off
            case .inactive: Words.FeatureStatus.inactive
            case .preparing: Words.FeatureStatus.preparing
            case .error: Words.FeatureStatus.error
            }
        }
        strings.nabuCasaAccount = Words.nabuCasaAccount
        strings.manageAccount = Words.manageAccount
        strings.signOut = Words.signOut
        strings.signOutConfirm = Words.signOutConfirm
        strings.resetData = Words.resetData
        strings.resetDataConfirmTitle = Words.resetDataConfirmTitle
        strings.resetDataConfirmText = Words.resetDataConfirmText
        strings.reset = Words.reset
        strings.resetDataFailed = Words.resetDataFailed
        strings.remoteTitle = Words.remoteTitle
        strings.remoteReconnecting = Words.remoteReconnecting
        strings.remotePreparing = { status in
            switch status {
            case .error: Words.RemotePreparing.error
            case .loading: Words.RemotePreparing.loading
            case .loaded: Words.RemotePreparing.loaded
            default: Words.RemotePreparing.other
            }
        }
        strings.remoteInfo = Words.remoteInfo
        strings.remoteWillBeAvailable = Words.remoteWillBeAvailable
        strings.learnHowItWorks = Words.learnHowItWorks
        strings.remoteSecurityOptions = Words.remoteSecurityOptions
        strings.remoteExternalActivation = Words.remoteExternalActivation
        strings.remoteExternalActivationSecondary = Words.remoteExternalActivationSecondary
        strings.remoteCertificateInfo = Words.remoteCertificateInfo
        strings.remoteCertificateExpire = { Words.remoteCertificateExpire($0) }
        strings.remoteMoreInfo = Words.remoteMoreInfo
        strings.remoteTipCustomDomain = Words.remoteTipCustomDomain
        strings.showAddress = Words.showAddress
        strings.hideAddress = Words.hideAddress
        strings.certificateInformation = Words.certificateInformation
        strings.certificateExpirationDate = Words.certificateExpirationDate
        strings.certificateAutoRenewed = Words.certificateAutoRenewed
        strings.certificateFingerprint = Words.certificateFingerprint
        strings.certificateAlternativeNames = Words.certificateAlternativeNames
        strings.close = Words.close
        strings.ttsTitle = Words.ttsTitle
        strings.assistCardTitle = Words.assistCardTitle
        strings.assistDescription = Words.assistDescription
        strings.assistConfigure = Words.assistConfigure
        strings.ttsDefaultLanguage = Words.ttsDefaultLanguage
        strings.ttsDefaultLanguageDescription = Words.ttsDefaultLanguageDescription
        strings.ttsDefaultVoice = Words.ttsDefaultVoice
        strings.ttsDefaultVoiceDescription = Words.ttsDefaultVoiceDescription
        strings.ttsSelectedVoiceId = Words.ttsSelectedVoiceId
        strings.ttsCopyVoiceId = Words.ttsCopyVoiceId
        strings.ttsTry = Words.ttsTry
        strings.ttsUnableToSaveLanguage = Words.ttsUnableToSaveLanguage
        strings.ttsUnableToSaveVoice = Words.ttsUnableToSaveVoice
        strings.ttsTip = Words.ttsTip
        strings.sttCardTitle = Words.sttCardTitle
        strings.sttDescription = Words.sttDescription
        strings.iceServersTitle = Words.iceServersTitle
        strings.iceServersInfo = Words.iceServersInfo
        strings.webhooksTitle = Words.webhooksTitle
        strings.webhooksInfo = Words.webhooksInfo
        strings.webhooksLoading = Words.webhooksLoading
        strings.webhooksNone = Words.webhooksNone
        strings.webhooksIntegrations = Words.webhooksIntegrations
        strings.webhooksAutomation = Words.webhooksAutomation
        strings.webhooksLearnMore = Words.webhooksLearnMore
        strings.webhooksManage = Words.webhooksManage
        strings.webhooksDisableError = Words.webhooksDisableError
        strings.webhooksCompanionTitle = Words.webhooksCompanionTitle
        strings.webhooksCompanionInfo = Words.webhooksCompanionInfo
        strings.webhooksAboutTitle = Words.webhooksAboutTitle
        strings.webhooksAboutInfo = Words.webhooksAboutInfo
        strings.webhooksExamples = [
            Words.WebhooksExamples.item1,
            Words.WebhooksExamples.item2,
            Words.WebhooksExamples.item3,
            Words.WebhooksExamples.item4,
            Words.WebhooksExamples.item5,
        ]
        strings.webhooksAboutNote = Words.webhooksAboutNote
        strings.cloudhookFor = { Words.cloudhookFor($0) }
        strings.cloudhookManaged = Words.cloudhookManaged
        strings.cloudhookDisableInfo = Words.cloudhookDisableInfo
        strings.cloudhookDisableLink = Words.cloudhookDisableLink
        strings.cloudhookPublicURL = Words.cloudhookPublicUrl
        strings.cloudhookDocumentation = Words.cloudhookDocumentation
        strings.cloudhookDisableTitle = Words.cloudhookDisableTitle
        strings.cloudhookDisableText = { Words.cloudhookDisableText($0) }
        strings.companionTitle = Words.companionTitle
        strings.companionConnectedTitle = Words.companionConnectedTitle
        strings.companionConnectedIntro = Words.companionConnectedIntro
        strings.companionBullets = [
            Words.CompanionBullets.item1,
            Words.CompanionBullets.item2,
            Words.CompanionBullets.item3,
            Words.CompanionBullets.item4,
            Words.CompanionBullets.item5,
        ]
        strings.companionWebhookTitle = Words.companionWebhookTitle
        strings.companionWebhookInfoOne = Words.companionWebhookInfoOne
        strings.companionWebhookInfoTwo = Words.companionWebhookInfoTwo
        strings.backupTitle = Words.backupTitle
        strings.backupCardTitle = Words.backupCardTitle
        strings.backupInfo = Words.backupInfo
        strings.backupBullets = [
            Words.BackupBullets.item1,
            Words.BackupBullets.item2,
            Words.BackupBullets.item3,
            Words.BackupBullets.item4,
        ]
        strings.backupStatusTitle = Words.backupStatusTitle
        strings.backupConfigure = Words.backupConfigure
        strings.alexaTitle = Words.alexaTitle
        strings.alexaInfo = Words.alexaInfo
        strings.alexaNotConfiguredTitle = Words.alexaNotConfiguredTitle
        strings.alexaNotConfiguredText = Words.alexaNotConfiguredText
        strings.alexaEnableSkill = Words.alexaEnableSkill
        strings.configDocumentation = Words.configDocumentation
        strings.alexaExposeNewInfo = Words.alexaExposeNewInfo
        strings.alexaStateReportingInfo = Words.alexaStateReportingInfo
        strings.stateReportingError = { $0 ? Words.StateReportingError.enable : Words.StateReportingError.disable }
        strings.googleTitle = Words.googleTitle
        strings.googleInfo = Words.googleInfo
        strings.googleNotConfiguredTitle = Words.googleNotConfiguredTitle
        strings.googleNotConfiguredText = Words.googleNotConfiguredText
        strings.googleSSLWarningTitle = Words.googleSslWarningTitle
        strings.googleSSLWarningText = Words.googleSslWarningText
        strings.exposeNewEntities = Words.exposeNewEntities
        strings.googleExposeNewInfo = Words.googleExposeNewInfo
        strings.enableStateReporting = Words.enableStateReporting
        strings.googleStateReportingInfo = Words.googleStateReportingInfo
        strings.googleSecurityDevices = Words.googleSecurityDevices
        strings.googlePinInfo = Words.googlePinInfo
        strings.googleDevicesPin = Words.googleDevicesPin
        strings.googlePinHint = Words.googlePinHint
        strings.googlePinError = Words.googlePinError
        strings.save = Words.save
        strings.showEntities = Words.showEntities
        strings.exposedEntities = { $0 == 1 ? Words.ExposedEntities.one($0) : Words.ExposedEntities.other($0) }
        strings.manualConfig = Words.manualConfig
        return strings
    }
}
