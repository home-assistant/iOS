import HADashboardUIKit
import SwiftUI

extension RegistriesPreviewFixtures {
    /// What the preview server knows of each entry beyond what the lists keep.
    private static let entryDetails: [String: HADashboardValue] = [
        "supports_unload": true,
        "supports_remove_device": true,
        "supports_reconfigure": true,
        "supported_subentry_types": [:],
        "num_subentries": 0,
        "pref_disable_new_entities": false,
        "pref_disable_polling": true,
        "disabled_by": .null,
    ]

    /// An entry of the preview home in full, as `config_entries/get_single` answers it.
    static func configEntry(_ entryId: String) -> HADashboardValue {
        let entries = DashboardConfigPreviewFixtures.configEntries.arrayValue ?? []
        let entry = entries.first { $0["entry_id"]?.stringValue == entryId }
            ?? ["entry_id": .string(entryId), "domain": .string(entryId), "title": .string(entryId)]
        var fields = entryDetails
        fields["num_subentries"] = .number(entryId == "zha" ? 1 : 0)
        return .object(fields.merging(entry.objectValue ?? [:]) { _, own in own })
    }

    /// The preview home's OAuth applications.
    static let applicationCredentials: HADashboardValue = [
        [
            "id": "google_1234",
            "domain": "google",
            "client_id": "1234-abcd.apps.googleusercontent.com",
            "client_secret": "secret",
            "name": "Home Assistant calendar",
            "auth_domain": "google",
        ],
        [
            "id": "spotify_5678",
            "domain": "spotify",
            "client_id": "5678efgh",
            "client_secret": "secret",
            "name": "Spotify at home",
            "auth_domain": "spotify",
        ],
    ]

    /// The integrations of the preview server that take credentials.
    static let applicationCredentialsConfig: HADashboardValue = [
        "domains": ["google", "spotify"],
        "integrations": [
            "google": [
                "description_placeholders": [
                    "oauth_consent_url": "https://console.cloud.google.com/apis/credentials/consent",
                    "more_info_url": "https://www.home-assistant.io/integrations/google/",
                    "oauth_creds_url": "https://console.cloud.google.com/apis/credentials",
                ],
            ],
            "spotify": [:],
        ],
    ]

    /// What the preview integrations say of their credentials, as the server's
    /// `application_credentials` words have it.
    static let credentialWords: [String: String] = [
        "component.google.title": "Google Calendar",
        "component.spotify.title": "Spotify",
        "component.google.application_credentials.description":
            "Follow the [instructions]({more_info_url}) for [OAuth consent screen]({oauth_consent_url}) to give "
            + "Home Assistant access to your Google Calendar. You also need to create Application Credentials "
            + "linked to your Calendar:\n1. Go to [Credentials]({oauth_creds_url}) and select "
            + "**Create Credentials**.\n1. From the drop-down list select **OAuth client ID**.\n"
            + "1. Select **TV and Limited Input devices** for the Application Type.",
    ]

    /// What the server answers a request about the entries, `nil` for any other.
    static func entriesAnswer(_ request: RegistriesServerRequest) -> HADashboardValue? {
        switch request {
        case let .configEntry(entryId):
            return ["config_entry": configEntry(entryId)]
        case let .updateConfigEntry(entryId, changes):
            return ["require_restart": false, "config_entry": configEntry(entryId).merging(changes)]
        case .disableConfigEntry, .enableConfigEntry, .deleteConfigEntry, .reloadConfigEntry:
            return ["require_restart": false]
        case .subentries:
            return [
                [
                    "subentry_id": "zha_group",
                    "subentry_type": "group",
                    "title": "Living room lights",
                    "unique_id": .null,
                ],
            ]
        case .diagnosticsHandlers:
            return [
                ["domain": "hue", "handlers": ["config_entry": true, "device": true]],
                ["domain": "zha", "handlers": ["config_entry": true, "device": true]],
                ["domain": "cast", "handlers": ["config_entry": true, "device": false]],
            ]
        case let .diagnosticsHandler(domain):
            return [
                "domain": .string(domain),
                "handlers": ["config_entry": true, "device": .bool(domain != "cast")],
            ]
        case let .signPath(path):
            return ["path": .string("\(path)?authSig=preview")]
        case .applicationCredentials:
            return applicationCredentials
        case .applicationCredentialsConfig:
            return applicationCredentialsConfig
        case .applicationCredentialsConfigEntry:
            return [:]
        case let .createApplicationCredential(domain, clientId, _, name):
            return [
                "id": .string("\(domain)_new"),
                "domain": .string(domain),
                "client_id": .string(clientId),
                "name": name.map(HADashboardValue.string) ?? .null,
            ]
        default:
            return nil
        }
    }
}
