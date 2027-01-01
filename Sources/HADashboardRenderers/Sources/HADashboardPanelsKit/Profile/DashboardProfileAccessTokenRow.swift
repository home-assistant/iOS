import HADashboardUIKit
import HAEntityDisplayKit
import SwiftUI

/// One long-lived access token (`ha-long-lived-access-tokens-card`): its name, when it was made, and
/// a button to delete it after the frontend's confirmation.
struct DashboardProfileAccessTokenRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @State private var isConfirmingDelete = false

    let token: RefreshToken
    let locale: FrontendLocale
    let onDelete: () async -> Void

    var body: some View {
        let name = token.clientName ?? token.clientId
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(name)
                if let createdAt = token.createdAt {
                    Text(strings.profileAccessTokensCreated(RelativeTimeFormatting.relativeTime(createdAt, locale)))
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            Button {
                isConfirmingDelete = true
            } label: {
                Image(systemSymbol: .trash)
                    .accessibilityLabel(strings.profileDelete)
            }
            .buttonStyle(.haBorderless)
            .disabled(token.isCurrent)
            .confirmationDialog(
                strings.profileAccessTokensConfirmDeleteTitle,
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible
            ) {
                Button(strings.profileDelete, role: .destructive) {
                    Task {
                        await onDelete()
                    }
                }
                Button(strings.cancelLabel, role: .cancel) {}
            } message: {
                Text(strings.profileAccessTokensConfirmDeleteText(name))
            }
        }
        .haThemedFont()
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardProfileAccessTokenRow(
                token: RefreshToken(
                    id: "node-red",
                    clientId: "",
                    clientName: "Node-RED",
                    type: .longLivedAccessToken,
                    createdAt: Date().addingTimeInterval(-86400 * 300)
                ),
                locale: FrontendLocale(language: "en"),
                onDelete: {}
            )
        }
    }
}
