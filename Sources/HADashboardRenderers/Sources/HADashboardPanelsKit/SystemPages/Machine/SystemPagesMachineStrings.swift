import Foundation

/// The words of the machine's pages (network, hardware, storage), in English: the frontend's
/// (`src/translations/en.json`), key by key. A value with arguments is a function of them. What
/// the older system pages already said is still read from ``DashboardSystemStrings``.
public struct SystemPagesMachineStrings {
    // MARK: Network: hostname (`supervisor-hostname`)

    /// `ui.panel.config.network.supervisor.hostname.title`
    public var hostnameTitle = "Hostname"
    /// `ui.panel.config.network.supervisor.hostname.description`
    public var hostnameDescription = "The name your instance will have on your network"
    /// `ui.panel.config.network.supervisor.hostname.failed_to_set_hostname`
    public var hostnameFailed = "Setting hostname failed"
    /// `ui.common.save`
    public var save = "Save"

    // MARK: Network: the Supervisor's interfaces (`supervisor-network`)

    /// `ui.panel.config.network.supervisor.title`
    public var interfacesTitle = "Configure network interfaces"
    /// `ui.panel.config.network.supervisor.connected_to`: "Connected to {ssid}"
    public var interfaceConnectedTo: (_ ssid: String) -> String = { "Connected to \($0)" }
    /// `ui.panel.config.network.supervisor.scan_ap`
    public var interfaceScan = "Search networks"
    /// `ui.panel.config.network.supervisor.access_points`
    public var interfaceAccessPoints = "Wi-Fi networks"
    /// `ui.panel.config.network.supervisor.reset`
    public var interfaceReset = "Reset configuration"
    /// `ui.panel.config.network.supervisor.signal_strength`
    public var interfaceSignalStrength = "Signal strength"
    /// `ui.panel.config.network.supervisor.open`
    public var interfaceAuthOpen = "Open"
    /// `ui.panel.config.network.supervisor.wep`
    public var interfaceAuthWEP = "WEP"
    /// `ui.panel.config.network.supervisor.wpa`
    public var interfaceAuthWPA = "WPA-PSK"
    /// `ui.panel.config.network.supervisor.wpa3`
    public var interfaceAuthWPA3 = "WPA3-SAE"
    /// `ui.panel.config.network.supervisor.wifi`
    public var interfaceWifi = "Wi-Fi"
    /// `ui.panel.config.network.supervisor.wifi_password`
    public var interfaceWifiPassword = "Wi-Fi password"
    /// `ui.panel.config.network.supervisor.warning`
    public var interfaceWarning = "If you are changing the Wi-Fi, IP or gateway addresses, you might lose the "
        + "connection!"
    /// `ui.panel.config.network.supervisor.static`
    public var interfaceStatic = "Static"
    /// `ui.panel.config.network.supervisor.auto`
    public var interfaceAuto = "Automatic"
    /// `ui.panel.config.network.supervisor.disabled`
    public var interfaceDisabled = "Disabled"
    /// `ui.panel.config.network.supervisor.ip`
    public var interfaceIP = "IP address"
    /// `ui.panel.config.network.supervisor.netmask`
    public var interfaceNetmask = "Netmask"
    /// `ui.panel.config.network.supervisor.prefix`
    public var interfacePrefix = "Subnet prefix"
    /// `ui.panel.config.network.supervisor.add_address`
    public var interfaceAddAddress = "Add address"
    /// `ui.panel.config.network.supervisor.gateway`
    public var interfaceGateway = "Gateway address"
    /// `ui.panel.config.network.supervisor.dns_server`
    public var interfaceDNSServer = "DNS server"
    /// `ui.panel.config.network.supervisor.add_dns_server`
    public var interfaceAddDNSServer = "Add DNS server"
    /// `ui.panel.config.network.supervisor.custom_dns`
    public var interfaceCustomDNS = "Custom"
    /// `ui.panel.config.network.supervisor.failed_to_change`
    public var interfaceFailedToChange = "Failed to change network settings"
    /// What the frontend says, untranslated, when a scan fails.
    public var interfaceScanFailed = "Failed to scan for accesspoints"
    /// `ui.common.delete`
    public var delete = "Delete"

    // MARK: Network: the addresses (`ha-config-url-form`)

    /// `ui.panel.config.url.description`
    public var urlDescription = "Configure what website addresses Home Assistant should share with other devices when "
        + "they need to fetch data from Home Assistant (for example, to play text-to-speech or other hosted media)."
    /// `ui.panel.config.url.manage_ha_cloud`
    public var urlManageCloud = "Manage Home Assistant Link"
    /// `ui.panel.config.url.external_get_ha_cloud`
    public var urlGetCloud = "If you're looking for a fast and secure way to connect to Home Assistant no matter where "
        + "you are, start a trial for Home Assistant Link today. Every purchase supports the development of Home "
        + "Assistant."
    /// `ui.panel.config.cloud.register.start_trial`
    public var urlStartTrial = "Start trial"
    /// `ui.panel.config.url.ha_cloud_remote_not_enabled`
    public var urlRemoteNotEnabled = "Your Home Assistant Link remote connection is currently not enabled."
    /// `ui.panel.config.url.enable_remote`
    public var urlEnableRemote = "Enable"
    /// `ui.panel.config.url.internal_url_automatic_description`
    public var urlAutomaticDescription = "Use the configured network settings"
    /// `ui.panel.config.url.internal_url_https_error_title`
    public var urlHTTPSErrorTitle = "Invalid local network URL"
    /// `ui.panel.config.url.internal_url_https_error_description`
    public var urlHTTPSErrorDescription = "You have configured an HTTPS certificate in Home Assistant. This means that "
        + "your internal URL needs to be set to a domain covered by the certificate."
    /// `ui.panel.config.url.internal_url_placeholder`: "{protocol}://192.168.1.100{port}"
    public var urlInternalPlaceholder: (_ scheme: String, _ port: String) -> String = { "\($0)://192.168.1.100\($1)" }
    /// `ui.panel.config.url.external_url_placeholder`: "{protocol}://example.duckdns.org{port}"
    public var urlExternalPlaceholder: (_ scheme: String, _ port: String) -> String = {
        "\($0)://example.duckdns.org\($1)"
    }

    /// `ui.panel.config.url.invalid_url`
    public var urlInvalid = "Invalid URL"
    /// What the fields' buttons are called: show or hide a hidden address, copy it.
    public var urlShow = "Show"
    public var urlHide = "Hide"
    /// `ui.common.copy`
    public var copy = "Copy"

    // MARK: Network: the HTTP server (`ha-config-http-form`)

    /// `ui.panel.config.network.http.caption`
    public var httpTitle = "HTTP server"
    /// `ui.panel.config.network.http.description`
    public var httpDescription = "Configure how Home Assistant serves its web interface. Saving restarts Home "
        + "Assistant."
    /// `ui.panel.config.network.http.save`
    public var httpSave = "Save"
    /// `ui.panel.config.network.http.save_no_changes`
    public var httpSaveNoChanges = "Nothing changed — no restart needed."
    /// `ui.panel.config.network.http.save_error`
    public var httpSaveError = "Could not save the HTTP configuration."
    /// `ui.panel.config.network.http.port_warning`
    public var httpPortWarning = "Clients such as the Home Assistant mobile apps will lose their connection until you "
        + "update the URL in their settings. If Home Assistant is not confirmed reachable on the new port, the "
        + "change is rolled back automatically after 5 minutes."
    /// `ui.panel.config.network.http.server_host_warning`
    public var httpServerHostWarning = "Leave this empty to listen on all interfaces. If you set specific addresses, "
        + "Home Assistant is only reachable through those — binding it only to an address that other devices can't "
        + "reach (for example localhost) will make it unreachable from those devices."
    /// `ui.panel.config.network.http.invalid_host`
    public var httpInvalidHost = "Enter a valid IP address or hostname."
    /// `ui.panel.config.network.http.invalid_network`
    public var httpInvalidNetwork = "Enter a valid IP address or network."
    /// `ui.panel.config.network.http.invalid_port`
    public var httpInvalidPort = "Enter a port number between 1 and 65535."
    /// `ui.panel.config.network.http.invalid_login_attempts_threshold`
    public var httpInvalidLoginAttempts = "Enter a number between 1 and 1000."
    /// `ui.panel.config.network.http.running_default`
    public var httpRunningDefault = "Your saved HTTP configuration could not be applied, so Home Assistant is running "
        + "on the built-in default configuration."
    /// `ui.panel.config.network.http.running_default_legacy_port`
    public var httpRunningDefaultLegacyPort = "Your saved HTTP configuration could not be applied, and the default "
        + "port was unavailable, so Home Assistant is running on the built-in default configuration on the previous "
        + "default port."
    /// `ui.panel.config.network.http.reverted_not_confirmed`
    public var httpRevertedNotConfirmed = "The last HTTP configuration change was not confirmed in time and was rolled "
        + "back. Home Assistant is running on the previous configuration."
    /// `ui.panel.config.network.http.reverted_failed`: "The last HTTP configuration change could not be ap…"
    public var httpRevertedFailed: (_ error: String) -> String = {
        "The last HTTP configuration change could not be applied and was rolled back. Home Assistant is "
            + "running on the previous configuration. Reason: \($0)"
    }

    /// `ui.panel.config.network.http.reverted_action`
    public var httpRevertedAction = "Review the change"
    /// `ui.panel.config.network.http.save_confirm.title`
    public var httpSaveConfirmTitle = "Restart required"
    /// `ui.panel.config.network.http.save_confirm.text`
    public var httpSaveConfirmText = "Saving will restart Home Assistant to apply the new HTTP settings."
    /// `ui.panel.config.network.http.save_confirm.confirm`
    public var httpSaveConfirmAction = "Save and restart"
    /// `ui.panel.config.network.http.restart_address.title`
    public var httpRestartAddressTitle = "Home Assistant is restarting"
    /// `ui.panel.config.network.http.restart_address.text`
    public var httpRestartAddressText = "The address changed. Once Home Assistant has restarted, you can reach it at:"
    /// `ui.panel.config.network.http.restart_address.note`
    public var httpRestartAddressNote = "Depending on your network setup, this address may not be reachable from this "
        + "device."
    /// `ui.panel.config.network.http.ssl_profile_modern_v6`
    public var httpProfileModernV6 = "Modern v6"
    /// `ui.panel.config.network.http.ssl_profile_modern_v6_description`
    public var httpProfileModernV6Description = "TLS 1.3 only. Recommended for most setups. Browsers and apps have "
        + "supported it since around 2018."
    /// `ui.panel.config.network.http.ssl_profile_intermediate_v6`
    public var httpProfileIntermediateV6 = "Intermediate v6"
    /// `ui.panel.config.network.http.ssl_profile_intermediate_v6_description`
    public var httpProfileIntermediateV6Description = "TLS 1.2 and newer with current ciphers. Choose this if older "
        + "devices or apps cannot connect."
    /// `ui.panel.config.network.http.ssl_profile_modern_v4`
    public var httpProfileModernV4 = "Modern v4 (outdated)"
    /// `ui.panel.config.network.http.ssl_profile_modern_v4_description`
    public var httpProfileModernV4Description = "TLS 1.2 and newer with older ciphers, following the 2016 Mozilla "
        + "guidelines. Kept for existing setups."
    /// `ui.panel.config.network.http.ssl_profile_intermediate_v4`
    public var httpProfileIntermediateV4 = "Intermediate v4 (outdated)"
    /// `ui.panel.config.network.http.ssl_profile_intermediate_v4_description`
    public var httpProfileIntermediateV4Description = "TLS 1.2 and newer with legacy ciphers, following the 2016 "
        + "Mozilla guidelines. Kept for existing setups."
    /// `ui.panel.config.network.http.sections.ssl`
    public var httpSectionSSL = "SSL/TLS"
    /// `ui.panel.config.network.http.sections.reverse_proxy`
    public var httpSectionReverseProxy = "Reverse proxy"
    /// `ui.panel.config.network.http.sections.ip_banning`
    public var httpSectionIPBanning = "IP banning"
    /// `ui.panel.config.network.http.sections.advanced`
    public var httpSectionAdvanced = "More options"
    /// `ui.panel.config.network.http.fields.server_port`
    public var httpFieldServerPort = "Server port"
    /// `ui.panel.config.network.http.fields.server_host`
    public var httpFieldServerHost = "Listen addresses"
    /// `ui.panel.config.network.http.fields.ssl_certificate`
    public var httpFieldSSLCertificate = "SSL certificate path"
    /// `ui.panel.config.network.http.fields.ssl_key`
    public var httpFieldSSLKey = "SSL key path"
    /// `ui.panel.config.network.http.fields.ssl_peer_certificate`
    public var httpFieldSSLPeerCertificate = "SSL peer certificate path"
    /// `ui.panel.config.network.http.fields.ssl_peer_certificate_remote`
    public var httpFieldSSLPeerCertificateRemote = "Require client certificates for remote access"
    /// `ui.panel.config.network.http.fields.ssl_profile`
    public var httpFieldSSLProfile = "SSL profile"
    /// `ui.panel.config.network.http.fields.cors_allowed_origins`
    public var httpFieldCORSAllowedOrigins = "CORS allowed origins"
    /// `ui.panel.config.network.http.fields.use_x_forwarded_for`
    public var httpFieldUseXForwardedFor = "Trust X-Forwarded-For"
    /// `ui.panel.config.network.http.fields.trusted_proxies`
    public var httpFieldTrustedProxies = "Trusted proxies"
    /// `ui.panel.config.network.http.fields.use_x_frame_options`
    public var httpFieldUseXFrameOptions = "Send X-Frame-Options"
    /// `ui.panel.config.network.http.fields.ip_ban_enabled`
    public var httpFieldIPBanEnabled = "Enable IP banning"
    /// `ui.panel.config.network.http.fields.login_attempts_unlimited`
    public var httpFieldLoginAttemptsUnlimited = "Unlimited login attempts"
    /// `ui.panel.config.network.http.fields.login_attempts_threshold`
    public var httpFieldLoginAttemptsThreshold = "Login attempts before ban"
    /// `ui.panel.config.network.http.helpers.server_port`: "The port Home Assistant listens on. Default is {po…"
    public var httpHelperServerPort: (_ port: String) -> String = {
        "The port Home Assistant listens on. Default is \($0)."
    }

    /// `ui.panel.config.network.http.helpers.server_host`
    public var httpHelperServerHost = "IP addresses or hostnames to bind to. Leave empty to listen on all interfaces."
    /// `ui.panel.config.network.http.helpers.ssl_certificate`
    public var httpHelperSSLCertificate = "Absolute path to your TLS certificate (for example, /ssl/fullchain.pem)."
    /// `ui.panel.config.network.http.helpers.ssl_key`
    public var httpHelperSSLKey = "Absolute path to your TLS private key (for example, /ssl/privkey.pem)."
    /// `ui.panel.config.network.http.helpers.ssl_peer_certificate`
    public var httpHelperSSLPeerCertificate = "Absolute path to the certificate authority that signs your client "
        + "certificates. Home Assistant requires them on local connections when SSL is set up."
    /// `ui.panel.config.network.http.helpers.ssl_peer_certificate_remote`
    public var httpHelperSSLPeerCertificateRemote = "Require client certificates on remote access through Home "
        + "Assistant Link. Needs an SSL peer certificate."
    /// `ui.panel.config.network.http.helpers.ssl_profile`
    public var httpHelperSSLProfile = "Mozilla server side TLS profile, named after the guideline version it follows."
    /// `ui.panel.config.network.http.helpers.cors_allowed_origins`
    public var httpHelperCORSAllowedOrigins = "Origins that may make cross-origin requests. Include the scheme, for "
        + "example https://example.com."
    /// `ui.panel.config.network.http.helpers.use_x_forwarded_for`
    public var httpHelperUseXForwardedFor = "Trust the X-Forwarded-For header behind a reverse proxy. Requires the "
        + "trusted proxies list below."
    /// `ui.panel.config.network.http.helpers.trusted_proxies`
    public var httpHelperTrustedProxies = "Reverse-proxy IP addresses or CIDR networks allowed to set X-Forwarded-For. "
        + "Use a network address, not a host."
    /// `ui.panel.config.network.http.helpers.use_x_frame_options`
    public var httpHelperUseXFrameOptions = "Send the X-Frame-Options header to help prevent clickjacking."
    /// `ui.panel.config.network.http.helpers.ip_ban_enabled`
    public var httpHelperIPBanEnabled = "Automatically ban IP addresses after repeated failed logins. IP bans do not "
        + "expire automatically. To remove a ban, delete the IP address from ip_bans.yaml in your configuration "
        + "directory, then restart Home Assistant."
    /// `ui.panel.config.network.http.helpers.login_attempts_unlimited`
    public var httpHelperLoginAttemptsUnlimited = "Never ban an IP address, no matter how many login attempts fail."
    /// `ui.panel.config.network.http.helpers.login_attempts_threshold`
    public var httpHelperLoginAttemptsThreshold = "Failed login attempts before an IP address is banned."

    // MARK: The HTTP server's configuration on trial (`dialog-http-pending-config`)

    /// `ui.dialogs.http_pending_config.title`
    public var httpPendingTitle = "Confirm new HTTP server configuration"
    /// `ui.dialogs.http_pending_config.description`
    public var httpPendingDescription = "Home Assistant has restarted with new HTTP server settings. Confirm to keep "
        + "them, or revert to undo the change."
    /// `ui.dialogs.http_pending_config.auto_revert`: "Settings will automatically revert in {time}."
    public var httpPendingAutoRevert: (_ time: String) -> String = { "Settings will automatically revert in \($0)." }
    /// `ui.dialogs.http_pending_config.reverted`
    public var httpPendingReverted = "Home Assistant reverted the HTTP server settings."
    /// `ui.dialogs.http_pending_config.changes_label`
    public var httpPendingChangesLabel = "Changed settings:"
    /// `ui.dialogs.http_pending_config.not_set`
    public var httpPendingNotSet = "Not set"
    /// `ui.dialogs.http_pending_config.confirm`
    public var httpPendingConfirm = "Confirm"
    /// `ui.dialogs.http_pending_config.revert`
    public var httpPendingRevert = "Revert"
    /// `ui.dialogs.http_pending_config.close`
    public var httpPendingClose = "Close"
    /// `ui.dialogs.http_pending_config.confirm_error`: "Failed to confirm the new configuration: {error}"
    public var httpPendingConfirmError: (_ error: String) -> String = {
        "Failed to confirm the new configuration: \($0)"
    }

    /// `ui.dialogs.http_pending_config.revert_error`: "Failed to revert the configuration: {error}"
    public var httpPendingRevertError: (_ error: String) -> String = { "Failed to revert the configuration: \($0)" }
    /// `ui.common.yes`
    public var yes = "Yes"
    /// `ui.common.no`
    public var no = "No"

    // MARK: Network: the adapters (`ha-config-network`, `ha-network`)

    /// `ui.panel.config.network.adapter.auto_configure_manual_hint`
    public var adapterAutoConfigureHint = "Uncheck to manually select network adapters"
    /// `ui.panel.config.network.adapter.adapter`
    public var adapterAdapter = "Adapter"
    /// `ui.common.default`
    public var adapterDefault = "Default"

    // MARK: Hardware (`ui.panel.config.hardware.*`)

    /// `ui.panel.config.hardware.caption`
    public var hardwareTitle = "Hardware"
    /// `ui.panel.config.hardware.processor`
    public var hardwareProcessor = "Processor"
    /// `ui.panel.config.hardware.memory`
    public var hardwareMemory = "Memory"
    /// `ui.panel.config.hardware.loading_system_data`
    public var hardwareLoadingSystemData = "Loading processor and memory data..."
    /// `ui.panel.config.hardware.generic_hardware`
    public var hardwareGeneric = "Generic hardware"
    /// `ui.panel.config.hardware.documentation`
    public var hardwareDocumentation = "Documentation"
    /// `ui.panel.config.hardware.documentation_description`
    public var hardwareDocumentationDescription = "Find extra information about your device"
    /// `ui.panel.config.hardware.system_hardware.title`
    public var hardwareSystemHardware = "System hardware"
    /// `ui.panel.config.hardware.system_hardware.search`
    public var hardwareSearch = "Search hardware"
    /// `ui.panel.config.hardware.system_hardware.failed_to_get`
    public var hardwareFailedToGet = "Failed to get available hardware"
    /// `ui.panel.config.system_dashboard.restart_homeassistant`
    public var hardwareRestart = "Restart Home Assistant"

    // MARK: Storage (`ui.panel.config.storage.*`)

    /// `ui.panel.config.storage.network_mounts.title`
    public var mountsTitle = "Additional storage"
    /// `ui.panel.config.storage.network_mounts.reload`
    public var mountsReload = "Reload storage"
    /// `ui.panel.config.storage.network_mounts.no_mounts`
    public var mountsNone = "No additional storage configured"
    /// `ui.panel.config.storage.network_mounts.mount_usage.*`, by the usage's raw value.
    public var mountUsages = ["backup": "Backup", "media": "Media", "share": "Share"]
    /// `ui.panel.config.storage.network_mounts.mount_type.*`, by the type's raw value.
    public var mountTypes = [
        "nfs": "Network File System (NFS)", "cifs": "Samba/Windows (CIFS)", "disk": "Local disk",
    ]
    /// `ui.panel.config.storage.datadisk.title`
    public var dataDiskTitle = "Move data disk"
    /// `ui.panel.config.storage.datadisk.description`
    public var dataDiskDescription: (_ currentPath: String, _ minutes: Int) -> String = { path, minutes in
        "You are currently using '\(path)' as data disk. Moving the data disk will reboot your device and it's "
            + "estimated to take \(minutes) minutes. Your Home Assistant installation will not be accessible during "
            + "this period. Do not disconnect the power during the move!"
    }

    /// `ui.panel.config.storage.datadisk.extra_information`
    public var dataDiskExtra: (_ size: String, _ serial: String) -> String = { "Size: \($0), S/N: \($1)" }
    /// `ui.panel.config.storage.datadisk.select_device`
    public var dataDiskSelect = "Select new data disk"
    /// `ui.panel.config.storage.datadisk.no_devices_title`
    public var dataDiskNoDevicesTitle = "No suitable storage found"
    /// `ui.panel.config.storage.datadisk.no_devices_text`
    public var dataDiskNoDevicesText = "There is no suitable external device found. The storage capacity of the "
        + "external data disk must be larger than the storage capacity of the existing disk."
    /// `ui.panel.config.storage.datadisk.moving`
    public var dataDiskMoving = "Moving data disk"
    /// `ui.panel.config.storage.datadisk.moving_desc`
    public var dataDiskMovingDescription = "Rebooting and moving data disk. Please have patience."
    /// `ui.panel.config.storage.datadisk.failed_to_move`
    public var dataDiskFailed = "Failed to move data disk"
    /// `ui.panel.config.storage.datadisk.move`
    public var dataDiskMove = "Move"
    /// `ui.common.menu`
    public var menu = "Menu"

    public init() {}
}
