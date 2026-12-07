import Shared
import SwiftUI

/// Title, body and complementary hint of the connection/re-authentication empty state, shared by
/// `HomeAssistantStandByView` and `WebViewEmptyStateView`.
struct WebViewEmptyStateMessage: View {
    let style: WebViewEmptyStateStyle
    let server: Server
    let complementaryMessageAction: () -> Void

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            Text(style.title)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            Text(bodyText)
                .font(.callout)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignSystem.Spaces.two)
            if let complementaryMessage = style.complementaryMessage {
                Button(action: complementaryMessageAction) {
                    Text(complementaryMessage)
                        .font(.caption2.italic())
                        .foregroundColor(.haPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, DesignSystem.Spaces.two)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var bodyText: String {
        switch style {
        case .disconnected, .inFlight, .unauthenticated, .answeredByAnotherServer, .loggedOut:
            style.body
        case .recoveredServerNeedingReauthentication:
            L10n.Onboarding.ServerImport.Reauthenticate.message(server.info.name)
        case .serverCertificateUntrusted:
            L10n.WebView.EmptyState.ServerCertificate.Untrusted.body(server.info.name)
        case .clientCertificateRequired:
            L10n.WebView.EmptyState.ClientCertificate.Required.body(server.info.name)
        case .clientCertificateRejected:
            L10n.WebView.EmptyState.ClientCertificate.Rejected.body(server.info.name)
        }
    }
}

#Preview("Untrusted Server Certificate") {
    WebViewEmptyStateMessage(
        style: .serverCertificateUntrusted,
        server: ServerFixture.standard,
        complementaryMessageAction: {}
    )
}

#Preview("Client Certificate Required") {
    WebViewEmptyStateMessage(
        style: .clientCertificateRequired,
        server: ServerFixture.standard,
        complementaryMessageAction: {}
    )
}

#Preview("Client Certificate Rejected") {
    WebViewEmptyStateMessage(
        style: .clientCertificateRejected,
        server: ServerFixture.standard,
        complementaryMessageAction: {}
    )
}

#Preview("Disconnected") {
    WebViewEmptyStateMessage(
        style: .disconnected,
        server: ServerFixture.standard,
        complementaryMessageAction: {}
    )
}

#Preview("In-flight") {
    WebViewEmptyStateMessage(
        style: .inFlight,
        server: ServerFixture.standard,
        complementaryMessageAction: {}
    )
}

#Preview("Recovered Reauthentication") {
    WebViewEmptyStateMessage(
        style: .recoveredServerNeedingReauthentication,
        server: ServerFixture.standard,
        complementaryMessageAction: {}
    )
}
