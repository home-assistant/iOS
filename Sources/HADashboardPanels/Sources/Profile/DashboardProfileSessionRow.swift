import HADashboardUI
import HAEntityDisplay
import SwiftUI

/// One session of the refresh tokens card (`ha-refresh-tokens-card`): which app it is, when it was
/// made, last used and expires, and a menu to make it expire or not, and to delete it, each after
/// the frontend's confirmation where it asks for one.
struct DashboardProfileSessionRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    /// What the menu asked to be confirmed.
    @State private var confirming: Confirmation?

    private enum Confirmation {
        case delete
        case neverExpire
    }

    let token: RefreshToken
    let locale: FrontendLocale
    let onSetExpiry: (Bool) async -> Void
    let onDelete: () async -> Void

    var body: some View {
        let name = DashboardProfileSessionRow.name(of: token, strings: strings)
        HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
            MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(name)
                Group {
                    if let createdAt = token.createdAt {
                        Text(strings.profileSessionsCreated(relative(createdAt)))
                    }
                    if token.isCurrent {
                        HStack(spacing: DesignSystem.Spaces.half) {
                            Circle()
                                .fill(Color.haSuccessColor)
                                .frame(width: Self.dotSize, height: Self.dotSize)
                            Text(strings.profileSessionsCurrent)
                        }
                    } else if let lastUsedAt = token.lastUsedAt {
                        Text(strings.profileSessionsLastUsed(relative(lastUsedAt), token.lastUsedIP ?? ""))
                    } else {
                        Text(strings.profileSessionsNotUsed)
                    }
                    if let expiresAt = token.expiresAt {
                        Text(strings.profileSessionsExpires(relative(expiresAt)))
                    } else {
                        Text(strings.profileSessionsNeverExpires)
                    }
                }
                .font(.footnote)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            Menu {
                Button {
                    if token.expiresAt == nil {
                        Task {
                            await onSetExpiry(true)
                        }
                    } else {
                        confirming = .neverExpire
                    }
                } label: {
                    if token.expiresAt == nil {
                        Label(strings.profileSessionsEnableExpiration, systemSymbol: .clockBadgeCheckmark)
                    } else {
                        Label(strings.profileSessionsDisableExpiration, systemSymbol: .clockBadgeXmark)
                    }
                }
                Button(role: .destructive) {
                    confirming = .delete
                } label: {
                    Label(strings.profileDelete, systemSymbol: .trash)
                }
                .disabled(token.isCurrent)
            } label: {
                Image(systemSymbol: .ellipsisCircle)
                    .imageScale(.large)
                    .accessibilityLabel(name)
            }
            .buttonStyle(.borderless)
            .confirmationDialog(
                confirming == .delete
                    ? strings.profileSessionsConfirmDeleteTitle
                    : strings.profileSessionsConfirmDisableExpirationTitle,
                isPresented: Binding(get: { confirming != nil }, set: {
                    if !$0 {
                        confirming = nil
                    }
                }),
                titleVisibility: .visible,
                presenting: confirming
            ) { confirmation in
                switch confirmation {
                case .delete:
                    Button(strings.profileDelete, role: .destructive) {
                        Task {
                            await onDelete()
                        }
                    }
                case .neverExpire:
                    Button(strings.profileDisable, role: .destructive) {
                        Task {
                            await onSetExpiry(false)
                        }
                    }
                }
                Button(strings.cancelLabel, role: .cancel) {}
            } message: { confirmation in
                switch confirmation {
                case .delete: Text(strings.profileSessionsConfirmDeleteText(name))
                case .neverExpire: Text(strings.profileSessionsConfirmDisableExpirationText(name))
                }
            }
        }
    }

    /// What the frontend calls the app or the browser a session is in.
    static func name(of token: RefreshToken, strings: DashboardPanelStrings) -> String {
        switch token.client {
        case .iOS: strings.profileSessionsIOSApp
        case .android: strings.profileSessionsAndroidApp
        case .unknown: token.clientName ?? token.clientId
        }
    }

    private var icon: MaterialDesignIcons {
        switch token.client {
        case .iOS: .appleIcon
        case .android: .androidIcon
        case .unknown: .webIcon
        }
    }

    private func relative(_ date: Date) -> String {
        RelativeTimeFormatting.relativeTime(date, locale)
    }

    private static var iconSize: CGFloat {
        24
    }

    private static var dotSize: CGFloat {
        8
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardProfileSessionRow(
                token: RefreshToken(
                    id: "phone",
                    clientId: RefreshTokenClient.iOS.rawValue,
                    createdAt: Date().addingTimeInterval(-86400 * 30),
                    lastUsedAt: Date(),
                    isCurrent: true
                ),
                locale: FrontendLocale(language: "en"),
                onSetExpiry: { _ in },
                onDelete: {}
            )
        }
    }
}
