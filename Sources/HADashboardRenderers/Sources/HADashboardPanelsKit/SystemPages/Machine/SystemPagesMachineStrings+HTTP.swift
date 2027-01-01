import HADashboardUIKit

extension SystemPagesMachineStrings {
    /// What a setting of the HTTP server is called (`ui.panel.config.network.http.fields.*`), by
    /// the form's field name.
    func httpFieldLabel(_ name: String) -> String {
        if name == HTTPConfigForm.unlimitedKey {
            return httpFieldLoginAttemptsUnlimited
        }
        guard let field = HTTPConfigField(rawValue: name) else {
            return name
        }
        return switch field {
        case .serverPort: httpFieldServerPort
        case .serverHost: httpFieldServerHost
        case .sslCertificate: httpFieldSSLCertificate
        case .sslKey: httpFieldSSLKey
        case .sslPeerCertificate: httpFieldSSLPeerCertificate
        case .sslPeerCertificateRemote: httpFieldSSLPeerCertificateRemote
        case .sslProfile: httpFieldSSLProfile
        case .corsAllowedOrigins: httpFieldCORSAllowedOrigins
        case .useXForwardedFor: httpFieldUseXForwardedFor
        case .trustedProxies: httpFieldTrustedProxies
        case .useXFrameOptions: httpFieldUseXFrameOptions
        case .ipBanEnabled: httpFieldIPBanEnabled
        case .loginAttemptsThreshold: httpFieldLoginAttemptsThreshold
        }
    }

    /// What a setting of the HTTP server is for (`ui.panel.config.network.http.helpers.*`).
    /// - Parameter defaultPort: The built-in port, which the port's helper names.
    func httpFieldHelper(_ name: String, defaultPort: Int) -> String? {
        if name == HTTPConfigForm.unlimitedKey {
            return httpHelperLoginAttemptsUnlimited
        }
        guard let field = HTTPConfigField(rawValue: name) else {
            return nil
        }
        return switch field {
        case .serverPort: httpHelperServerPort(String(defaultPort))
        case .serverHost: httpHelperServerHost
        case .sslCertificate: httpHelperSSLCertificate
        case .sslKey: httpHelperSSLKey
        case .sslPeerCertificate: httpHelperSSLPeerCertificate
        case .sslPeerCertificateRemote: httpHelperSSLPeerCertificateRemote
        case .sslProfile: httpHelperSSLProfile
        case .corsAllowedOrigins: httpHelperCORSAllowedOrigins
        case .useXForwardedFor: httpHelperUseXForwardedFor
        case .trustedProxies: httpHelperTrustedProxies
        case .useXFrameOptions: httpHelperUseXFrameOptions
        case .ipBanEnabled: httpHelperIPBanEnabled
        case .loginAttemptsThreshold: httpHelperLoginAttemptsThreshold
        }
    }

    /// A section's title (`ui.panel.config.network.http.sections.*`), by its name in the schema.
    func httpSectionTitle(_ name: String) -> String {
        switch name {
        case "ssl": httpSectionSSL
        case "reverse_proxy": httpSectionReverseProxy
        case "ip_banning": httpSectionIPBanning
        case "advanced": httpSectionAdvanced
        default: name
        }
    }

    /// A TLS profile's name and what it is for; an unknown one is written as it came.
    func httpProfile(_ profile: HTTPSSLProfile) -> (label: String, description: String) {
        switch profile {
        case .modernV6: (httpProfileModernV6, httpProfileModernV6Description)
        case .intermediateV6: (httpProfileIntermediateV6, httpProfileIntermediateV6Description)
        case .modernV4: (httpProfileModernV4, httpProfileModernV4Description)
        case .intermediateV4: (httpProfileIntermediateV4, httpProfileIntermediateV4Description)
        case .unknown: (profile.rawValue, "")
        }
    }

    /// What is said of a setting the form refused before sending it.
    func httpInvalid(_ field: HTTPConfigField) -> String {
        switch field {
        case .serverPort: httpInvalidPort
        case .loginAttemptsThreshold: httpInvalidLoginAttempts
        case .trustedProxies: httpInvalidNetwork
        case .serverHost: httpInvalidHost
        default: httpSaveError
        }
    }

    /// A setting's value as the confirmation lists it (`_formatValue`): "Not set" for none, yes
    /// or no, a list on one line, a TLS profile by its name.
    func httpValue(_ value: HADashboardValue?, of field: HTTPConfigField) -> String {
        guard let value, !value.isNull else {
            return httpPendingNotSet
        }
        if let flag = value.boolValue {
            return flag ? yes : no
        }
        if let list = value.arrayValue {
            return list.isEmpty ? httpPendingNotSet : list.map(Self.text).joined(separator: ", ")
        }
        if let text = value.stringValue {
            if text.isEmpty {
                return httpPendingNotSet
            }
            if field == .sslProfile, let profile = HTTPSSLProfile(rawValue: text), profile != .unknown {
                return httpProfile(profile).label
            }
            return text
        }
        return Self.text(value)
    }

    private static func text(_ value: HADashboardValue) -> String {
        if let text = value.stringValue {
            return text
        }
        if let number = value.doubleValue {
            return number.rounded() == number ? String(Int(number)) : String(number)
        }
        return String(describing: value)
    }
}
