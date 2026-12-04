import Shared

enum WebViewEmptyStateStyle: Equatable {
    case disconnected
    /// Disconnected while flight detection says the user is on a plane — same recovery
    /// actions as `.disconnected`, with a friendlier header and greeting.
    case inFlight
    case unauthenticated
    /// The session was refused, and this server's current refresh token has been both known and unknown
    /// to whatever answers the server's address (see `RefreshTokenHistory`). One Home Assistant can't do
    /// that, so two different systems are answering, and only one of them holds this device's login.
    /// Same recovery action as `.unauthenticated`; the copy explains the cause instead of an expired
    /// session, because logging in again only lasts until the other system answers.
    ///
    /// Possible causes, most likely first:
    /// - Two Home Assistant systems connected to the same Home Assistant Link, such as an old machine, a
    ///   test instance or a restored backup still running. They take turns holding the remote
    ///   connection, so the remote UI URL reaches one or the other.
    /// - A reverse proxy, load balancer or DNS entry that sends the server's address to two instances.
    /// - Rarely, a false positive: this device's session was deleted on the server (from the user's
    ///   profile, or by logging out elsewhere) within a minute of a login or refresh.
    case answeredByAnotherServer
    /// The user signed out from the frontend. Same recovery action as `.unauthenticated`, with copy
    /// that reads as a deliberate log out rather than an expired session.
    case loggedOut
    case recoveredServerNeedingReauthentication
    /// The server presented a certificate this device doesn't trust, such as a self-signed one or one from
    /// a private certificate authority. Nothing gets through the handshake until the user trusts it, which
    /// is also why a server that requires a client certificate never gets to ask for one before this.
    case serverCertificateUntrusted
    /// The server asked for a client certificate (mTLS) during the TLS handshake, but none is
    /// configured for this server on this device. The way back in is importing one.
    case clientCertificateRequired
    /// The server refused the client certificate configured for this server — expired, revoked or
    /// no longer the one the server expects. The way back in is importing a valid one.
    case clientCertificateRejected

    enum HeaderAccessory {
        case none
        case settings
        case hiddenDismiss
    }

    /// Builds the style for a client certificate problem the web view ran into.
    init(clientCertificateIssue: ClientCertificateIssue) {
        switch clientCertificateIssue {
        case .required:
            self = .clientCertificateRequired
        case .rejected:
            self = .clientCertificateRejected
        }
    }

    var title: String {
        switch self {
        case .disconnected:
            L10n.WebView.EmptyState.title
        case .inFlight:
            L10n.FlightGreetings.EmptyState.title
        case .unauthenticated:
            L10n.Unauthenticated.Message.title
        case .answeredByAnotherServer:
            L10n.WebView.EmptyState.AnsweredByAnotherServer.title
        case .loggedOut:
            L10n.WebView.EmptyState.LoggedOut.title
        case .recoveredServerNeedingReauthentication:
            L10n.Onboarding.ServerImport.Reauthenticate.title
        case .serverCertificateUntrusted:
            L10n.WebView.EmptyState.ServerCertificate.Untrusted.title
        case .clientCertificateRequired:
            L10n.WebView.EmptyState.ClientCertificate.Required.title
        case .clientCertificateRejected:
            L10n.WebView.EmptyState.ClientCertificate.Rejected.title
        }
    }

    var body: String {
        switch self {
        case .disconnected:
            L10n.WebView.EmptyState.body
        case .inFlight:
            L10n.FlightGreetings.EmptyState.body
        case .unauthenticated:
            L10n.Unauthenticated.Message.body
        case .answeredByAnotherServer:
            L10n.WebView.EmptyState.AnsweredByAnotherServer.body
        case .loggedOut:
            L10n.WebView.EmptyState.LoggedOut.body
        case .recoveredServerNeedingReauthentication, .serverCertificateUntrusted, .clientCertificateRequired,
             .clientCertificateRejected:
            // Server-specific copy, built by `WebViewEmptyStateMessage` from the server's name.
            ""
        }
    }

    var complementaryMessage: String? {
        switch self {
        case .inFlight:
            L10n.FlightGreetings.EmptyState.configureHint
        default:
            nil
        }
    }

    var primaryButtonTitle: String {
        switch self {
        case .disconnected, .inFlight:
            L10n.WebView.EmptyState.retryButton
        case .unauthenticated, .answeredByAnotherServer:
            L10n.WebView.EmptyState.reauthenticateButton
        case .loggedOut:
            L10n.WebView.EmptyState.LoggedOut.loginButton
        case .recoveredServerNeedingReauthentication:
            L10n.Onboarding.ServerImport.Reauthenticate.continueButton
        case .serverCertificateUntrusted:
            L10n.WebView.EmptyState.ServerCertificate.Untrusted.trustButton
        case .clientCertificateRequired, .clientCertificateRejected:
            L10n.WebView.EmptyState.ClientCertificate.importButton
        }
    }

    var secondaryButtonTitle: String {
        switch self {
        case .disconnected, .inFlight, .unauthenticated, .answeredByAnotherServer, .loggedOut,
             .recoveredServerNeedingReauthentication, .serverCertificateUntrusted, .clientCertificateRequired,
             .clientCertificateRejected:
            L10n.WebView.EmptyState.openSettingsButton
        }
    }

    var leadingHeaderAccessory: HeaderAccessory {
        switch self {
        case .disconnected, .inFlight:
            .none
        case .unauthenticated, .answeredByAnotherServer, .loggedOut, .serverCertificateUntrusted,
             .clientCertificateRequired,
             .clientCertificateRejected:
            .settings
        case .recoveredServerNeedingReauthentication:
            .none
        }
    }

    var trailingHeaderAccessory: HeaderAccessory {
        switch self {
        case .disconnected, .inFlight:
            .hiddenDismiss
        case .unauthenticated, .answeredByAnotherServer, .loggedOut, .serverCertificateUntrusted,
             .clientCertificateRequired,
             .clientCertificateRejected:
            .none
        case .recoveredServerNeedingReauthentication:
            .settings
        }
    }

    var showsSecondarySettingsButton: Bool {
        switch self {
        case .disconnected, .inFlight:
            true
        case .unauthenticated, .answeredByAnotherServer, .loggedOut, .recoveredServerNeedingReauthentication,
             .serverCertificateUntrusted, .clientCertificateRequired, .clientCertificateRejected:
            false
        }
    }

    /// Whether the primary action is something the user has to do for the app to work again (rather than
    /// a retry it could also perform itself), which the warning-colored button signals.
    var primaryActionRequiresAttention: Bool {
        switch self {
        case .disconnected, .inFlight:
            false
        case .unauthenticated, .answeredByAnotherServer, .loggedOut, .recoveredServerNeedingReauthentication,
             .serverCertificateUntrusted, .clientCertificateRequired, .clientCertificateRejected:
            true
        }
    }

    var showsServerPicker: Bool {
        switch self {
        case .disconnected, .inFlight, .unauthenticated, .answeredByAnotherServer, .loggedOut,
             .recoveredServerNeedingReauthentication, .serverCertificateUntrusted, .clientCertificateRequired,
             .clientCertificateRejected:
            true
        }
    }

    /// Whether the style is one of the client certificate (mTLS) problems, whose primary action imports a
    /// certificate instead of retrying or re-authenticating.
    var isClientCertificateIssue: Bool {
        switch self {
        case .clientCertificateRequired, .clientCertificateRejected:
            true
        case .disconnected, .inFlight, .unauthenticated, .answeredByAnotherServer, .loggedOut,
             .recoveredServerNeedingReauthentication, .serverCertificateUntrusted:
            false
        }
    }

    var urlPickerTitle: String {
        switch self {
        case .disconnected, .inFlight, .unauthenticated, .answeredByAnotherServer, .serverCertificateUntrusted,
             .clientCertificateRequired,
             .clientCertificateRejected:
            L10n.WebView.EmptyState.reauthenticateButton
        case .loggedOut:
            L10n.WebView.EmptyState.LoggedOut.loginButton
        case .recoveredServerNeedingReauthentication:
            L10n.Onboarding.ServerImport.Reauthenticate.urlPickerTitle
        }
    }
}
