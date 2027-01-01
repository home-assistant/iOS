import HADashboardUIKit
import SwiftUI

/// What the fixture server answers Home Assistant Cloud's pages with: a `cloud/status` shaped as
/// the frontend's `CloudStatus` types say a server sends it, a subscription, the voices of
/// Cloud's text-to-speech and the server's webhooks.
public enum DashboardCloudPreviewFixtures {
    /// `cloud/status` with nobody signed in, as the demo server answers it.
    public static let loggedOut: HADashboardValue = [
        "auto_login": .null, "logged_in": false, "cloud": "disconnected", "http_use_ssl": false,
    ]

    /// `cloud/status` with an account that was just made and waits for its address to be confirmed.
    public static let waitingForConfirmation: HADashboardValue = [
        "auto_login": ["email": "paulus@example.com", "failed": .null],
        "logged_in": false, "cloud": "disconnected", "http_use_ssl": false,
    ]

    /// The account the fixture server signs in.
    public static let email = "paulus@example.com"

    /// The webhook of the fixture server that has a cloudhook.
    public static let cloudhookId = "f3b1c2d4e5a697887766554433221100ffeeddccbbaa99887766554433221100"

    /// `cloud/status` with someone signed in (`CloudStatusLoggedIn`): connected, remote access on
    /// with its certificate ready, Alexa and Google on, a subscription that is active.
    public static let loggedIn: HADashboardValue = [
        "logged_in": true,
        "auto_login": .null,
        "cloud": "connected",
        "cloud_last_disconnect_reason": .null,
        "email": .string(email),
        "google_registered": true,
        "google_local_connected": true,
        "google_entities": [
            "include_domains": [], "include_entities": [], "exclude_domains": [], "exclude_entities": [],
        ],
        "alexa_registered": true,
        "alexa_entities": [
            "include_domains": [], "include_entities": [], "exclude_domains": [], "exclude_entities": [],
        ],
        "prefs": [
            "google_enabled": true,
            "alexa_enabled": true,
            "remote_enabled": true,
            "remote_allow_remote_enable": true,
            "google_secure_devices_pin": .null,
            "cloudhooks": [
                cloudhookId: [
                    "webhook_id": .string(cloudhookId),
                    "cloudhook_id": "wh_1a2b3c4d",
                    "cloudhook_url": "https://hooks.nabu.casa/gAAAAABexample",
                    "managed": false,
                ],
            ],
            "alexa_default_expose": .null,
            "alexa_report_state": true,
            "google_default_expose": .null,
            "google_report_state": true,
            "tts_default_voice": ["en-US", "JennyNeural"],
            "cloud_ice_servers_enabled": true,
            "onboarded_items": ["remote", "backup", "voice", "streaming"],
            "onboarding_postponed_until": .null,
        ],
        "remote_domain": "abcdefghijklmnopqrstuvwxyz012345.ui.nabu.casa",
        "remote_connected": true,
        "remote_certificate": [
            "common_name": "abcdefghijklmnopqrstuvwxyz012345.ui.nabu.casa",
            "expire_date": "2027-03-01T12:00:00+00:00",
            "fingerprint": "A1:B2:C3:D4:E5:F6:07:18:29:3A:4B:5C:6D:7E:8F:90:A1:B2:C3:D4",
            "alternative_names": ["abcdefghijklmnopqrstuvwxyz012345.ui.nabu.casa", "home.example.com"],
        ],
        "remote_certificate_status": "ready",
        "http_use_ssl": false,
        "active_subscription": true,
        "onboarding_postponed": false,
        "onboarding_completed": true,
    ]

    /// `cloud/subscription`: an active plan that renews on the first of March 2027.
    public static let subscription: HADashboardValue = [
        "human_description": "Home Assistant Cloud, monthly",
        "provider": "stripe",
        "plan_renewal_date": 1_803_902_400,
        "subscription": ["status": "active"],
    ]

    /// `cloud/tts/info`: triples of language, voice id and voice name.
    public static let textToSpeechInfo: HADashboardValue = [
        "languages": [
            ["en-US", "JennyNeural", "Jenny"],
            ["en-US", "GuyNeural", "Guy"],
            ["en-GB", "LibbyNeural", "Libby"],
            ["nl-NL", "ColetteNeural", "Colette"],
            ["nl-NL", "MaartenNeural", "Maarten"],
        ],
    ]

    /// `webhook/list`: an automation's webhook that has a cloudhook, an integration's that has
    /// none, a companion app's, and one that only answers on the local network.
    public static let webhooks: HADashboardValue = [
        [
            "webhook_id": .string(cloudhookId), "domain": "automation", "name": "Doorbell pressed",
            "local_only": false, "allowed_methods": ["POST", "PUT"],
        ],
        [
            "webhook_id": "netatmo-0a1b2c3d4e5f", "domain": "netatmo", "name": "Netatmo",
            "local_only": false, "allowed_methods": ["POST"],
        ],
        [
            "webhook_id": "a184d8206ab6b67d52befd50aa442310f1bbbf7796fe50ee9ad30f289872f345",
            "domain": "mobile_app", "name": "Mobile App: iPhone", "local_only": false,
            "allowed_methods": ["POST", "PUT"],
        ],
        [
            "webhook_id": "local-only-0001", "domain": "automation", "name": "Garage button",
            "local_only": true, "allowed_methods": ["POST"],
        ],
    ]

    /// What `/api/cloud/login` refuses an address that asks for a second factor with.
    public static let secondFactorEmail = "mfa@example.com"
    /// An address `/api/cloud/login` does not know.
    public static let unknownEmail = "nobody@example.com"
    /// An address whose account another Home Assistant is signed in to.
    public static let connectedElsewhereEmail = "elsewhere@example.com"

    /// The answer to a request about Cloud; `nil` for a request about something else. What a
    /// request changes is kept in the server's `cloudStatus`.
    @MainActor
    static func answer(
        _ request: VoiceServerRequest,
        server: DashboardVoicePreviewServer
    ) -> Result<HADashboardValue, VoiceServerError>? {
        switch request {
        case .cloudStatus:
            return .success(server.cloudStatus)
        case .cloudSubscription:
            return .success(subscription)
        case .cloudTextToSpeechInfo:
            return .success(textToSpeechInfo)
        case .webhooks:
            return .success(webhooks)
        case let .updateCloudPreferences(change):
            setPreferences(change.value.objectValue ?? [:], on: server)
            return .success(.null)
        case .connectCloudRemote:
            setPreferences(["remote_enabled": true], on: server)
            server.cloudStatus = server.cloudStatus.merging(["remote_connected": true])
            return .success(.null)
        case .disconnectCloudRemote:
            setPreferences(["remote_enabled": false], on: server)
            server.cloudStatus = server.cloudStatus.merging(["remote_connected": false])
            return .success(.null)
        case let .createCloudhook(webhookId):
            let cloudhook: HADashboardValue = [
                "webhook_id": .string(webhookId), "cloudhook_id": "wh_new",
                "cloudhook_url": "https://hooks.nabu.casa/gAAAAABnew", "managed": false,
            ]
            setCloudhook(cloudhook, for: webhookId, on: server)
            return .success(cloudhook)
        case let .deleteCloudhook(webhookId):
            setCloudhook(nil, for: webhookId, on: server)
            return .success(.null)
        case .removeCloudData, .cloudLogout:
            server.cloudStatus = loggedOut
            return .success(.null)
        case let .cloudLogin(email, _, checksConnection):
            return login(email: email, hasCode: false, checksConnection: checksConnection, server: server)
        case let .cloudLoginCode(email, _, checksConnection):
            return login(email: email, hasCode: true, checksConnection: checksConnection, server: server)
        case let .cloudForgotPassword(email):
            return email == unknownEmail
                ? .failure(VoiceServerError(code: "usernotfound", message: "User does not exist."))
                : .success(.null)
        case let .cloudRegister(email, _):
            if email == connectedElsewhereEmail {
                return .failure(VoiceServerError(code: "userexists", message: "An account with this email exists."))
            }
            server.cloudStatus = [
                "auto_login": ["email": .string(email), "failed": .null],
                "logged_in": false, "cloud": "disconnected", "http_use_ssl": false,
            ]
            return .success(.null)
        case .cancelCloudAutoLogin:
            server.cloudStatus = loggedOut
            return .success(.null)
        case .attemptCloudAutoLogin, .resendCloudAutoLoginConfirmation, .syncAlexaEntities, .syncGoogleEntities,
             .updateGoogleEntity:
            return .success(.null)
        case .postponeCloudOnboarding, .completeCloudOnboarding:
            return .success(server.cloudStatus)
        case .alexaEntities:
            return .success([
                [
                    "entity_id": "light.ceiling", "display_categories": ["LIGHT"],
                    "interfaces": ["Alexa.PowerController"],
                ],
            ])
        case .googleEntities:
            return .success([
                [
                    "entity_id": "cover.blinds", "traits": ["action.devices.traits.OpenClose"], "might_2fa": true,
                    "disable_2fa": false,
                ],
            ])
        case let .googleEntity(entityId):
            return .success([
                "entity_id": .string(entityId), "traits": ["action.devices.traits.OpenClose"], "might_2fa": true,
                "disable_2fa": false,
            ])
        case .alexaEntity:
            return .success(.null)
        case .cloudSupportPackage:
            return .success("## System information\n\nversion | core-2026.12.3\n")
        default:
            return nil
        }
    }

    @MainActor
    private static func login(
        email: String,
        hasCode: Bool,
        checksConnection: Bool?,
        server: DashboardVoicePreviewServer
    ) -> Result<HADashboardValue, VoiceServerError> {
        if email == unknownEmail {
            return .failure(VoiceServerError(code: "usernotfound", message: "User does not exist."))
        }
        if email == secondFactorEmail, !hasCode {
            return .failure(VoiceServerError(code: "mfarequired", message: "Multi-factor authentication required."))
        }
        if email == connectedElsewhereEmail, checksConnection != false {
            let details = #"{"remote_ip_address": "203.0.113.7", "connected_at": "2026-12-20T18:30:00+00:00", "#
                + #""name": "Cabin", "version": "2026.12.1"}"#
            return .failure(VoiceServerError(code: "alreadyconnectederror", message: details))
        }
        server.cloudStatus = loggedIn.merging(["email": .string(email)])
        return .success(["success": true])
    }

    @MainActor
    private static func setPreferences(_ fields: [String: HADashboardValue], on server: DashboardVoicePreviewServer) {
        var preferences = server.cloudStatus.objectValue?["prefs"]?.objectValue ?? [:]
        for (key, value) in fields {
            // A PIN that is cleared is kept as `null`, as the server answers it.
            preferences[key] = value
        }
        var status = server.cloudStatus.objectValue ?? [:]
        status["prefs"] = .object(preferences)
        server.cloudStatus = .object(status)
    }

    @MainActor
    private static func setCloudhook(
        _ cloudhook: HADashboardValue?,
        for webhookId: String,
        on server: DashboardVoicePreviewServer
    ) {
        var cloudhooks = server.cloudStatus["prefs"]?["cloudhooks"]?.objectValue ?? [:]
        cloudhooks[webhookId] = cloudhook
        setPreferences(["cloudhooks": .object(cloudhooks)], on: server)
    }
}
