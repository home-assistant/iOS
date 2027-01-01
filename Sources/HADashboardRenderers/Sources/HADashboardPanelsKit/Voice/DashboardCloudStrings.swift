import HADashboardUIKit

/// The words of Home Assistant Cloud's pages, in English unless the host hands translations in
/// through ``DashboardVoiceStrings/cloud``. A value with arguments is a function of them.
///
/// The English is the frontend's (`src/translations/en.json`), key by key, under
/// `ui.panel.config.cloud` unless said otherwise.
public struct DashboardCloudStrings {
    public init() {}

    // MARK: Shared

    /// The header of the start and account pages, which the frontend writes as it is.
    public var title = "Home Assistant Link"
    /// `ui.common.cancel`
    public var cancel = "Cancel"
    /// `ui.common.yes`
    public var yes = "Yes"
    /// `ui.common.no`
    public var no = "No"
    /// `ui.common.disable`
    public var disable = "Disable"
    /// `ui.dialogs.generic.ok`
    public var ok = "OK"
    /// `ui.common.unknown_error`
    public var unknownError = "Unknown error"
    /// What the sign-in and reset forms say when the server refused with no message.
    public var unknownErrorShort = "Unknown error"
    /// `ui.common.copied_clipboard`
    public var copied = "Copied to clipboard"
    /// `ui.panel.config.common.copy_link`
    public var copyLink = "Copy link"
    /// `ui.panel.config.common.learn_more`
    public var learnMore = "Learn more"
    /// `ui.common.successfully_saved`
    public var saved = "Successfully saved"
    /// The title of an alert that says a change failed.
    public var errorTitle = "Error"

    // MARK: Start (`cloud-start`, `login.*`)

    /// `login.hero_title`
    public var heroTitle = "Tools for your home, support for the Open Home"
    /// `login.hero_lead`
    public var heroLead = "The easy, secure, and private way to get more out of Home Assistant, and the simplest "
        + "way to fund its development."
    /// `login.<feature>_title`
    public var featureTitle: (CloudStartFeature) -> String = { feature in
        switch feature {
        case .support: "Support Home Assistant"
        case .remote: "Access from anywhere"
        case .backup: "Backups kept safe"
        case .voiceControl: "Alexa and Google Home made simple"
        case .voiceQuality: "Fast, accurate voice control"
        case .companion: "Secure app connectivity"
        }
    }

    /// `login.<feature>_body`
    public var featureBody: (CloudStartFeature) -> String = { feature in
        switch feature {
        case .support:
            "Your subscription directly funds the Open Home Foundation, keeping Home Assistant independent and "
                + "free from ads or data harvesting."
        case .remote:
            "Securely and privately reach your Home Assistant when you're away from home. Zero router "
                + "configuration, port forwarding, or complex VPNs."
        case .backup:
            "Your latest Home Assistant backup, automatically stored somewhere safe and only accessible with "
                + "your private key, ready to restore your full system with one click."
        case .voiceControl:
            "Ease your transition to Home Assistant, use your Google and Alexa speakers to control every "
                + "device. Set up in minutes, not hours."
        case .voiceQuality:
            "More languages and higher accuracy for your own private voice assistant powered by Home Assistant."
        case .companion:
            "The Home Assistant app on your mobile device forms a secure connection home, encrypting your "
                + "location and sensor data."
        }
    }

    /// `login.trial_note`
    public var trialNote = "Try free for a month. No payment information required up front."
    /// `login.partner_note`, as Markdown, with the link the frontend puts in it.
    public var partnerNote = "This service is run by our partner [Nabu Casa, Inc](https://www.nabucasa.com), a "
        + "company founded by the founders of Home Assistant."

    // MARK: Signing in (`cloud-login`, `login.*`)

    /// `login.sign_in`
    public var signIn = "Sign in"
    /// `login.sign_in_lead`
    public var signInLead = "Sign in to your Nabu Casa account."
    /// `login.email`
    public var email = "Email"
    /// `login.email_error_msg`
    public var emailError = "Invalid email"
    /// `login.password`
    public var password = "Password"
    /// `login.password_error_msg`
    public var passwordError = "Passwords are at least 8 characters"
    /// `login.totp_code_prompt_title`
    public var totpTitle = "Two-factor authentication"
    /// `login.totp_code`
    public var totpCode = "TOTP code"
    /// `login.submit`
    public var submit = "Submit"
    /// `login.forgot_password`
    public var forgotPassword = "Forgot password?"
    /// `login.alert_password_change_required`
    public var passwordChangeRequired = "You need to change your password before logging in."
    /// `login.alert_email_confirm_necessary` and its siblings: why signing in was refused, by its code.
    public var loginError: (CloudLoginErrorCode) -> String = { code in
        switch code {
        case .userNotConfirmed: "You need to confirm your email before logging in."
        case .mfaRequired: "You need to enter your two-factor authentication code."
        case .mfaExpiredOrNotStarted: "Multi-factor authentication expired, or not started. Please try again."
        case .invalidTotpCode: "Invalid two-factor authentication code."
        case .passwordChangeRequired: "You need to change your password before logging in."
        case .alreadyConnected, .userNotFound, .unknown: "Unknown error"
        }
    }

    // MARK: Another Home Assistant is signed in (`dialog_already_connected.*`)

    /// `dialog_already_connected.heading`
    public var alreadyConnectedHeading = "Account linked to other Home Assistant"
    /// `dialog_already_connected.description`
    public var alreadyConnectedDescription = "We noticed that another instance is currently connected to your "
        + "Home Assistant Link account. Your Home Assistant Link account can only be signed in to one Home "
        + "Assistant instance at a time. If you log in here, the other instance will be disconnected along with "
        + "its Home Assistant Link services and you will need to be physically present to reconnect it.\n\nNabu "
        + "Casa support is unable to remotely reconnect a disconnected Home Assistant instance."
    /// `dialog_already_connected.other_home_assistant`
    public var alreadyConnectedOther = "Other Home Assistant"
    /// `dialog_already_connected.instance_name`
    public var alreadyConnectedName = "Instance name"
    /// `dialog_already_connected.instance_version`
    public var alreadyConnectedVersion = "Instance version"
    /// `dialog_already_connected.ip_address`
    public var alreadyConnectedIP = "IP address"
    /// `dialog_already_connected.connected_at`
    public var alreadyConnectedAt = "Connected at"
    /// `dialog_already_connected.obfuscated_ip.show`
    public var alreadyConnectedShowIP = "Show IP address"
    /// `dialog_already_connected.obfuscated_ip.hide`
    public var alreadyConnectedHideIP = "Hide IP address"
    /// `dialog_already_connected.info_backups.title`
    public var alreadyConnectedBackupsTitle = "Home Assistant Link backups"
    /// `dialog_already_connected.info_backups.description`
    public var alreadyConnectedBackupsText = "Your Home Assistant Link backup may be overwritten if you proceed. "
        + "We strongly recommend downloading your current backup from your Nabu Casa account page before "
        + "continuing."
    /// `dialog_already_connected.login_here`
    public var alreadyConnectedLogInHere = "Log in here"

    // MARK: Resetting a password (`cloud-forgot-password`, `forgot_password.*`)

    /// `forgot_password.title`
    public var forgotTitle = "Forgot password"
    /// `forgot_password.subtitle`
    public var forgotSubtitle = "Forgot your password"
    /// `forgot_password.instructions`
    public var forgotInstructions = "Enter your email address, and we will send you a link to reset your password."
    /// `forgot_password.send_reset_email`
    public var forgotSend = "Send reset email"
    /// `forgot_password.check_your_email`
    public var forgotCheckEmail = "Check your email for instructions on how to reset your password."

    // MARK: Signing up (`cloud-register`, `register.*`)

    /// `register.headline`
    public var registerHeadline = "Start free trial"
    /// `register.create_account`
    public var registerCreateAccount = "Create account"
    /// `register.information`
    public var registerInformation = "Create an account to start your free one-month trial with Home Assistant "
        + "Link. No payment information necessary."
    /// `register.email_address`
    public var registerEmail = "Email address"
    /// `register.terms_notice`, as Markdown, with the links the frontend puts in it
    /// (`register.link_terms_conditions`, `register.link_privacy_policy`).
    public var registerTerms = "By creating an account, you agree to our [Terms and conditions]"
        + "(https://www.nabucasa.com/tos/) and [Privacy policy](https://www.nabucasa.com/privacy_policy/)."
    /// `register.start_trial`
    public var registerStartTrial = "Start trial"
    /// `register.sign_in_instead`
    public var registerSignInInstead = "Sign in instead"
    /// `register.check_your_email`
    public var registerCheckEmail = "Check your email"
    /// `register.confirm_email_body`
    public var registerConfirmBody: (_ email: String) -> String = {
        "Open the confirmation link in the email we just sent to \($0)."
    }

    /// `register.waiting_for_confirmation`
    public var registerWaiting = "Waiting for confirmation. We'll sign you in automatically."
    /// `register.checking_confirmation`
    public var registerChecking = "Checking for your confirmation…"
    /// `register.auto_login_failed`
    public var registerAutoLoginFailed = "We couldn't sign you in automatically. Confirm your email, then sign in."
    /// `register.nothing_arrived`, up to its link.
    public var registerNothingArrived = "Nothing arrived? Check your spam folder, or"
    /// `register.resend_link`
    public var registerResend = "resend the confirmation email"
    /// `register.clicked_confirm`
    public var registerClickedConfirm = "I opened the confirmation link"
    /// `register.verification_email_sent`
    public var registerVerificationSent = "Verification email sent. Check your inbox for instructions on how to "
        + "activate your account."

    // MARK: The account (`cloud-account`, `cloud-account-overview`, `account.*`)

    /// `account.thank_you_title`
    public var thankYouTitle = "Thank you!"
    /// `account.thank_you_note`
    public var thankYouNote = "It's because of people like you that we are able to make a great home automation "
        + "experience for everyone."
    /// `account.funding_note`
    public var fundingNote = "Every Home Assistant Link subscription funds the Open Home Foundation, paying "
        + "full-time developers to work on and keep the Home Assistant project independent. No private equity, no "
        + "ads, no data harvesting."
    /// `account.getting_renewal_date`
    public var gettingRenewalDate = "Getting renewal date…"
    /// `account.show_email`
    public var showEmail = "Show email"
    /// `account.hide_email`
    public var hideEmail = "Hide email"
    /// `account.subscription`
    public var subscription = "Subscription"
    /// `account.renews`, `account.trial_ends`, `account.expired_label`, `account.access_ends`,
    /// `account.status_unknown`: the subscription's line, with the date it renews or ends.
    public var subscriptionDetail: (CloudAccountState, _ date: String) -> String = { state, date in
        switch state {
        case .subscribed: "Renews \(date)"
        case .trial: "Trial ends \(date)"
        case .canceled: "Access ends \(date)"
        case .expired: "Expired"
        case .unknown: "Unknown"
        }
    }

    /// `account.overview.trial_title`, `canceled_title`, `expired_title`.
    public var subscriptionAlertTitle: (CloudAccountState) -> String = { state in
        switch state {
        case .trial: "Free trial"
        case .canceled: "Subscription canceled"
        case .expired: "Subscription expired"
        case .subscribed, .unknown: ""
        }
    }

    /// `account.overview.trial_text`, `canceled_text`, `expired_text`.
    public var subscriptionAlertText: (CloudAccountState, _ date: String) -> String = { state, date in
        switch state {
        case .trial:
            "Add a payment method before your trial ends to keep your Home Assistant Link features."
        case .canceled:
            "Your subscription is canceled. You'll keep your Home Assistant Link features until \(date)."
        case .expired:
            "Renew your subscription to restore remote access, backups, and voice."
        case .subscribed, .unknown:
            ""
        }
    }

    /// `account.overview.add_payment`, `resubscribe`, `renew`.
    public var subscriptionAlertAction: (CloudAccountState) -> String = { state in
        switch state {
        case .trial: "Add payment method"
        case .canceled: "Resubscribe"
        case .expired: "Renew subscription"
        case .subscribed, .unknown: ""
        }
    }

    /// `account.overview.features_title`
    public var featuresTitle = "Home Assistant Link features"
    /// `account.overview.features_intro`
    public var featuresIntro = "The best of Home Assistant, while funding its development. Securely reach your "
        + "home from anywhere, add voice assistants, keep an off-site backup, and more. Built by the team behind "
        + "Home Assistant."
    /// `account.overview.feature_remote`
    public var featureRemote = "Remote access"
    /// `account.overview.feature_backups`
    public var featureBackups = "Off-site backups"
    /// `account.overview.feature_voice`
    public var featureVoice = "Voice"
    /// `account.overview.feature_voice_sub`
    public var featureVoiceSub = "Text-to-speech and speech-to-text"
    /// `account.overview.feature_companion`
    public var featureCompanion = "Companion app"
    /// `account.overview.feature_companion_sub`
    public var featureCompanionSub = "Location and sensors"
    /// `account.overview.feature_alexa_google`
    public var featureAlexaGoogle = "Alexa and Google"
    /// `account.overview.alexa_google_both` and its siblings.
    public var assistantLinks: (CloudAssistantLinks) -> String = { links in
        switch links {
        case .both: "Alexa and Google linked"
        case .alexa: "Alexa linked"
        case .google: "Google linked"
        case .none: "Control your home with Amazon Alexa and Google Home"
        }
    }

    /// `account.overview.feature_cameras`
    public var featureCameras = "Cameras and streaming"
    /// `account.overview.feature_webhooks`
    public var featureWebhooks = "Webhooks"
    /// `account.overview.webhooks_active`
    public var webhooksActive: (Int) -> String = { "\($0) active" }
    /// `account.overview.on`, `off`, `inactive`, `preparing`, `error`.
    public var featureStatus: (CloudFeatureStatus) -> String = { status in
        switch status {
        case .on: "On"
        case .off: "Off"
        case .inactive: "Inactive"
        case .preparing: "Preparing"
        case .error: "Error"
        }
    }

    /// `account.nabu_casa_account`
    public var nabuCasaAccount = "Nabu Casa account"
    /// `account.manage_account`
    public var manageAccount = "Manage account"
    /// `account.sign_out`
    public var signOut = "Sign out"
    /// `account.sign_out_confirm`
    public var signOutConfirm = "Are you sure you want to sign out?"
    /// `account.reset_cloud_data`
    public var resetData = "Reset Home Assistant Link data"
    /// `account.reset_data_confirm_title`
    public var resetDataConfirmTitle = "Reset Home Assistant Link data?"
    /// `account.reset_data_confirm_text`
    public var resetDataConfirmText = "This will reset all your Home Assistant Link settings. This includes your "
        + "remote connection, Google Home, and Amazon Alexa integrations. This action cannot be undone."
    /// `account.reset`
    public var reset = "Reset"
    /// `account.reset_data_failed`
    public var resetDataFailed = "Failed to reset Home Assistant Link data"

    // MARK: Remote access (`cloud-remote-pref`, `account.remote.*`)

    /// `account.remote.title`
    public var remoteTitle = "Remote access"
    /// `account.remote.reconnecting`
    public var remoteReconnecting = "Not connected. Trying to reconnect."
    /// `account.remote.access_is_being_prepared`, `cerificate_loading`, `cerificate_loaded`,
    /// `cerificate_error`: what the page says while the certificate is not ready.
    public var remotePreparing: (CloudCertificateStatus?) -> String = { status in
        switch status {
        case .error: "There was an error generating the certificate, check your logs."
        case .loading: "Your certificate is loading."
        case .loaded: "Your certificate is loaded, waiting for validation."
        default: "Remote access is being prepared. We will notify you when it's ready."
        }
    }

    /// `account.remote.info`
    public var remoteInfo = "Home Assistant Link provides secure remote access to your instance while away from "
        + "home. For more information on remote access and these settings, visit our security documentation."
    /// `account.remote.info_instance_will_be_available`
    public var remoteWillBeAvailable = "Your instance will be available at your Nabu Casa URL."
    /// `account.remote.link_learn_how_it_works`
    public var learnHowItWorks = "Learn how it works"
    /// `account.remote.security_options`
    public var remoteSecurityOptions = "Security options"
    /// `account.remote.external_activation`
    public var remoteExternalActivation = "Allow external activation of remote access"
    /// `account.remote.external_activation_secondary`
    public var remoteExternalActivationSecondary = "If you disable remote access on this page, having this setting "
        + "enabled allows you to reactivate it remotely via your Nabu Casa account."
    /// `account.remote.certificate_info`
    public var remoteCertificateInfo = "Certificate information"
    /// `account.remote.certificate_expire`
    public var remoteCertificateExpire: (_ date: String) -> String = { "Certificate renewal at \($0)" }
    /// `account.remote.more_info`
    public var remoteMoreInfo = "More details"
    /// `account.remote.tip_custom_domain` with its link (`tip_custom_domain_link`).
    public var remoteTipCustomDomain = "Want to use your own domain name? Learn how to set up a custom domain."
    /// Showing and hiding the address, as the frontend's copy field does with its eye.
    public var showAddress = "Show"
    public var hideAddress = "Hide"

    // MARK: The certificate (`dialog-cloud-certificate`, `dialog_certificate.*`)

    /// `dialog_certificate.certificate_information`
    public var certificateInformation = "Certificate information"
    /// `dialog_certificate.certificate_expiration_date`
    public var certificateExpirationDate = "Certificate expiration date:"
    /// `dialog_certificate.will_be_auto_renewed`
    public var certificateAutoRenewed = "will be automatically renewed"
    /// `dialog_certificate.fingerprint`
    public var certificateFingerprint = "Certificate fingerprint:"
    /// `dialog_certificate.alternative_names`
    public var certificateAlternativeNames = "Alternative names:"
    /// `dialog_certificate.close`
    public var close = "Close"

    // MARK: Text-to-speech (`cloud-tts-pref`, `account.assist.*`, `account.tts.*`, `account.stt.*`)

    /// `account.tts.title`
    public var ttsTitle = "Text-to-speech"
    /// `account.assist.card_title`
    public var assistCardTitle = "Assist"
    /// `account.assist.description`
    public var assistDescription = "Assist allows you to control Home Assistant using natural language. It is "
        + "built on top of an open voice foundation and powered by knowledge provided by our community."
    /// `account.assist.configure`
    public var assistConfigure = "Configure"
    /// `account.tts.default_language`
    public var ttsDefaultLanguage = "Default language to use"
    /// `account.tts.default_language_description`
    public var ttsDefaultLanguageDescription = "Select the language for text-to-speech output."
    /// `account.tts.default_voice`
    public var ttsDefaultVoice = "Default voice to use"
    /// `account.tts.default_voice_description`
    public var ttsDefaultVoiceDescription = "Choose a voice for the selected language."
    /// `ui.components.media-browser.tts.selected_voice_id`
    public var ttsSelectedVoiceId = "Selected voice ID"
    /// `ui.components.media-browser.tts.copy_voice_id`
    public var ttsCopyVoiceId = "Copy voice ID"
    /// `account.tts.try`
    public var ttsTry = "Try"
    /// What the page says when the language could not be saved, before the server's words.
    public var ttsUnableToSaveLanguage = "Unable to save default language."
    /// What the page says when the voice could not be saved, before the server's words.
    public var ttsUnableToSaveVoice = "Unable to save default voice."
    /// `account.tts.tip`
    public var ttsTip = "You can use text-to-speech in automations and scripts by using the \"tts.cloud_say\" "
        + "action."
    /// `account.stt.card_title`
    public var sttCardTitle = "Speech-to-text"
    /// `account.stt.description`
    public var sttDescription = "Convert spoken language into text using our speech-to-text services. This is "
        + "used by Assist to understand your voice commands."

    // MARK: WebRTC (`cloud-ice-servers-pref`, `account.ice_servers.*`)

    /// `account.ice_servers.title`
    public var iceServersTitle = "WebRTC connections"
    /// `account.ice_servers.info`
    public var iceServersInfo = "Makes camera feeds and Music Assistant streaming faster and more reliable, over a "
        + "secure connection. Also used by go2rtc."

    // MARK: Webhooks (`cloud-webhooks`, `account.webhooks.*`, `dialog_cloudhook.*`)

    /// `account.webhooks.title`
    public var webhooksTitle = "Webhooks"
    /// `account.webhooks.info`
    public var webhooksInfo = "Anything that is configured to be triggered by a webhook can be given a publicly "
        + "accessible URL to allow you to send data back to Home Assistant from anywhere, without exposing your "
        + "instance to the internet."
    /// `account.webhooks.loading`
    public var webhooksLoading = "Loading…"
    /// `account.webhooks.no_hooks_yet` with what follows it, without its links.
    public var webhooksNone = "Looks like you have no webhooks yet. Get started by configuring a webhook-based "
        + "integration or by creating a webhook automation."
    /// `account.webhooks.no_hooks_yet_link_integration`
    public var webhooksIntegrations = "webhook-based integration"
    /// `account.webhooks.no_hooks_yet_link_automation`
    public var webhooksAutomation = "webhook automation"
    /// `account.webhooks.link_learn_more`
    public var webhooksLearnMore = "Learn more about creating webhook-powered automations"
    /// `account.webhooks.manage`
    public var webhooksManage = "Manage"
    /// `account.webhooks.disable_hook_error_msg`
    public var webhooksDisableError = "Failed to disable webhook:"
    /// `account.webhooks.companion_title`
    public var webhooksCompanionTitle = "Companion app webhooks"
    /// `account.webhooks.companion_info`
    public var webhooksCompanionInfo = "The Home Assistant app creates one of these automatically for each device "
        + "you connect. With your Home Assistant Link subscription they become cloudhooks, so your phone can send "
        + "location and sensor updates home from anywhere."
    /// `account.webhooks.about_title`
    public var webhooksAboutTitle = "What you can do with webhooks"
    /// `account.webhooks.about_info`
    public var webhooksAboutInfo = "Let an outside service send data into Home Assistant to trigger an automation. "
        + "Each gets its own secret URL, with no open ports."
    /// `account.webhooks.example_camera` and its four siblings, in the frontend's order.
    public var webhooksExamples = [
        "A Netatmo camera spots motion and Home Assistant reacts instantly. The integration sets up its own "
            + "webhook automatically.",
        "A location app like OwnTracks reports you are home and runs your arrival automation.",
        "An IFTTT applet or Node-RED flow triggers a scene or device.",
        "Tapping an NFC tag or running a phone shortcut fires an automation.",
        "An incoming SMS through Twilio kicks off an automation.",
    ]
    /// `account.webhooks.about_note`
    public var webhooksAboutNote = "Treat webhook URLs like passwords, and avoid wiring them to anything risky "
        + "like unlocking a door."
    /// `dialog_cloudhook.webhook_for`
    public var cloudhookFor: (_ name: String) -> String = { "Webhook for \($0)" }
    /// `dialog_cloudhook.managed_by_integration`
    public var cloudhookManaged = "This webhook is managed by an integration and cannot be disabled."
    /// `dialog_cloudhook.info_disable_webhook`
    public var cloudhookDisableInfo = "If you no longer want to use this webhook, you can"
    /// `dialog_cloudhook.link_disable_webhook`
    public var cloudhookDisableLink = "disable it"
    /// `dialog_cloudhook.public_url`
    public var cloudhookPublicURL = "Public address"
    /// `dialog_cloudhook.view_documentation`
    public var cloudhookDocumentation = "View documentation"
    /// `dialog_cloudhook.confirm_disable_title`
    public var cloudhookDisableTitle = "Disable webhook"
    /// `dialog_cloudhook.confirm_disable_text`
    public var cloudhookDisableText: (_ name: String) -> String = { "Webhook for \($0) will be disabled." }

    // MARK: The companion app (`cloud-companion-pref`, `account.companion.*`)

    /// `account.companion.title`
    public var companionTitle = "Companion app"
    /// `account.companion.connected_title`
    public var companionConnectedTitle = "Stay connected away from home"
    /// `account.companion.connected_intro`
    public var companionConnectedIntro = "With Home Assistant Link, the Home Assistant app keeps talking to your "
        + "home even when you're away, so the data your automations rely on stays current wherever you are."
    /// `account.companion.bullet_sensors` and its four siblings, in the frontend's order.
    public var companionBullets = [
        "Up-to-date sensors and location, even when you're away from home.",
        "Presence automations like \"I just left home\" keep running while you're out.",
        "Alerts that depend on your phone, like \"battery low\", keep firing on time.",
        "Everything travels over a secure connection, with no port forwarding and nothing on your network exposed.",
        "Push notifications are separate. They're delivered by Apple and Google and reach your phone even "
            + "without this connection.",
    ]
    /// `account.companion.webhook_title`
    public var companionWebhookTitle = "Automatic webhook"
    /// `account.companion.webhook_info_one`
    public var companionWebhookInfoOne = "When you set up the Home Assistant app, it registers a webhook "
        + "automatically. With your Home Assistant Link subscription that becomes a cloudhook, a unique secret URL "
        + "hosted on Home Assistant Link."
    /// `account.companion.webhook_info_two`
    public var companionWebhookInfoTwo = "Your phone uses it to send location and sensor updates back home from "
        + "anywhere, without opening ports or exposing your instance. You'll see it listed under Webhooks; "
        + "there's no need to manage it yourself."

    // MARK: Off-site backup (`cloud-backup-pref`, `account.backup.*`)

    /// `account.backup.title`
    public var backupTitle = "Off-site backup"
    /// `account.backup.card_title`
    public var backupCardTitle = "About off-site backup"
    /// `account.backup.cloud_info`
    public var backupInfo = "You have the option to store an encrypted Home Assistant backup on Home Assistant "
        + "Link. This is included in your subscription at no extra cost."
    /// `account.backup.cloud_info_one_backup` and its three siblings, in the frontend's order.
    public var backupBullets = [
        "One encrypted backup is stored off-site. When a new backup is created, the older version is "
            + "automatically deleted.",
        "The maximum backup size is 5 GB. If the backup exceeds this limit, you will receive a notification.",
        "Backups stored off-site are always encrypted. The encryption key is included in the emergency kit.",
        "Nabu Casa has no access to your data or encryption key.",
    ]
    /// `account.backup.status_card_title`
    public var backupStatusTitle = "My backup"
    /// `account.backup.configure`
    public var backupConfigure = "Configure"

    // MARK: Alexa (`cloud-alexa-pref`, `account.alexa.*`)

    /// `account.alexa.title`
    public var alexaTitle = "Alexa"
    /// `account.alexa.info`
    public var alexaInfo = "With the Alexa integration for Home Assistant Link you'll be able to control all your "
        + "Home Assistant devices via any Alexa-enabled device."
    /// `account.alexa.not_configured_title`
    public var alexaNotConfiguredTitle = "Continue setting up Alexa"
    /// `account.alexa.not_configured_text`
    public var alexaNotConfiguredText = "Before you can use Alexa, you need to activate the Home Assistant skill "
        + "for Alexa in the Alexa app."
    /// `account.alexa.enable_ha_skill`
    public var alexaEnableSkill = "Enable the Home Assistant skill for Alexa"
    /// `account.alexa.config_documentation`
    public var configDocumentation = "Configuration documentation"
    /// `account.alexa.expose_new_entities_info`
    public var alexaExposeNewInfo = "Should new entities be exposed to Alexa automatically? Exposes supported "
        + "devices that are not classified as security devices."
    /// `account.alexa.info_state_reporting`
    public var alexaStateReportingInfo = "If you enable state reporting, Home Assistant will send all state "
        + "changes of exposed entities to Amazon. This allows you to always see the latest states in the Alexa "
        + "app and use the state changes to create routines."
    /// `account.alexa.state_reporting_error` with `account.alexa.enable` or `disable` in it.
    public var stateReportingError: (_ enabling: Bool) -> String = {
        "Unable to \($0 ? "enable" : "disable") report state."
    }

    // MARK: Google (`cloud-google-pref`, `account.google.*`)

    /// `account.google.title`
    public var googleTitle = "Google Home"
    /// `account.google.info`
    public var googleInfo = "With the Google Home integration for Home Assistant Link, you'll be able to control "
        + "all your Home Assistant devices via any Google Home-enabled device."
    /// `account.google.not_configured_title`
    public var googleNotConfiguredTitle = "Continue setting up Google Home"
    /// `account.google.not_configured_text`
    public var googleNotConfiguredText = "To start using Google Home, add the 'Home Assistant Link by Nabu Casa' "
        + "service in the Google Home app on your smartphone."
    /// `account.google.http_use_ssl_warning_title`
    public var googleSSLWarningTitle = "Local communication unavailable"
    /// `account.google.http_use_ssl_warning_text`
    public var googleSSLWarningText = "Google devices will not be able to talk locally with Home Assistant, "
        + "because you have configured an SSL certificate for your HTTP integration."
    /// `account.google.expose_new_entities`
    public var exposeNewEntities = "Expose new entities"
    /// `account.google.expose_new_entities_info`
    public var googleExposeNewInfo = "Should new entities be exposed to Google Home automatically? Exposes "
        + "supported devices that are not classified as security devices."
    /// `account.google.enable_state_reporting`
    public var enableStateReporting = "Enable state reporting"
    /// `account.google.info_state_reporting`
    public var googleStateReportingInfo = "If you enable state reporting, Home Assistant will send all state "
        + "changes of exposed entities to Google. This speeds up voice commands and allows you to always see the "
        + "latest states in the Google app."
    /// `account.google.security_devices`
    public var googleSecurityDevices = "Security devices"
    /// `account.google.enter_pin_info`
    public var googlePinInfo = "Please enter a PIN to interact with security devices. Security devices are doors, "
        + "garage doors, and locks. You will be asked to say/enter this PIN when interacting with security "
        + "devices via Google Home."
    /// `account.google.devices_pin`
    public var googleDevicesPin = "Security devices PIN"
    /// `account.google.enter_pin_hint`
    public var googlePinHint = "Enter a PIN to use security devices"
    /// `account.google.enter_pin_error`
    public var googlePinError = "Unable to store PIN:"
    /// What saves the PIN, as leaving the field does in the frontend (`ui.common.save`).
    public var save = "Save"
    /// `account.google.show_entities`
    public var showEntities = "Show entities"
    /// `account.google.exposed_entities`
    public var exposedEntities: (Int) -> String = { $0 == 1 ? "\($0) entity exposed" : "\($0) entities exposed" }
    /// `account.google.manual_config`
    public var manualConfig = "Editing which entities are exposed via the UI is disabled because you have "
        + "configured entity filters in configuration.yaml."
}
