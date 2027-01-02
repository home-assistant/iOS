import Foundation
import Shared
import SwiftUI

struct OnboardingWelcomeView: View {
    private enum Constants {
        static let distanceToTop: CGFloat = 50
        static let logoWidth: CGFloat = 120
        static let logoHeight: CGFloat = 120
        static let distanceBetweenLogoAndTitle: CGFloat = 46
    }

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var showLearnMore = false
    /// Advances to the servers list; the onboarding container swaps content in place (no navigation
    /// push — tearing the container down with a pushed page leaks its hosting view).
    let continueAction: () -> Void
    /// Offered only while the previous Home Assistant app is installed on this device, as a notice
    /// under the welcome text rather than a button: the transfer is a stopgap, not a feature.
    var transferAction: (() -> Void)?

    /// In a short window (closed iPhone Duo or any iPhone in landscape) the bottom buttons would
    /// cover most of the content, so the actions move into the navigation bar instead.
    private var showsActionsInToolbar: Bool {
        verticalSizeClass == .compact
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.three) {
                    Spacer()
                    logoBlock
                    textBlock
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .frame(maxWidth: Sizes.maxWidthForLargerScreens)
                .padding(.top, Constants.distanceToTop)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom, content: {
                if !showsActionsInToolbar {
                    continueButtonBlock
                }
            })
            // Laid out inside the safe area, then shifted by half the horizontal inset asymmetry
            // (iPhone Duo camera or vertical bar) so it reads as centered on the whole display.
            .offset(x: SafeAreaCenteringOffset.horizontal(safeAreaInsets: proxy.safeAreaInsets))
        }
        .toolbar {
            if showsActionsInToolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(L10n.Onboarding.Welcome.Updated.secondaryButton) {
                        showLearnMore = true
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.Onboarding.Welcome.primaryButtonCompact, action: continueAction)
                        .fontWeight(.semibold)
                        .tint(Color.haPrimary)
                        .accessibilityIdentifier(AccessibilityIdentifier.onboardingWelcomeContinue.rawValue)
                }
            }
        }
        #if os(macOS)
        .background(Color(uiColor: .systemBackground))
        #endif
        .sheet(isPresented: $showLearnMore) {
            SafariWebView(url: AppConstants.WebURLs.homeAssistantCompanionGetStarted)
        }
    }

    private var logoBlock: some View {
        VStack(spacing: Constants.distanceBetweenLogoAndTitle) {
            Image(.logo)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .accessibilityLabel(L10n.Onboarding.Welcome.Logo.accessibilityLabel)
                .frame(
                    width: Constants.logoWidth,
                    height: Constants.logoHeight,
                    alignment: .center
                )
                .launchSplashLogoAnchor()
            Text(verbatim: headerText)
                .font(DesignSystem.Font.largeTitle.bold())
                .padding(.horizontal, DesignSystem.Spaces.two)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var headerText: String {
        transferAction == nil
            ? L10n.Onboarding.Welcome.header
            : L10n.Onboarding.Welcome.TransferNotice.header
    }

    private var bodyText: String {
        transferAction == nil
            ? L10n.Onboarding.Welcome.Updated.body
            : L10n.Onboarding.Welcome.TransferNotice.movedBody
    }

    private var textBlock: some View {
        VStack(alignment: .center, spacing: DesignSystem.Spaces.two) {
            Text(verbatim: bodyText)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let transferAction {
                HAAlertView(
                    title: L10n.Onboarding.Welcome.TransferNotice.title,
                    alertType: .warning,
                    narrow: true
                ) {
                    Text(verbatim: L10n.Onboarding.Welcome.TransferNotice.shortBody)
                        .padding(.vertical, DesignSystem.Spaces.one)
                } action: {
                    Button(L10n.Onboarding.Welcome.TransferNotice.startButton, action: transferAction)
                        .font(DesignSystem.Font.body.bold())
                        .tint(Color.haPrimary)
                        .accessibilityIdentifier(AccessibilityIdentifier.onboardingWelcomeTransfer.rawValue)
                }
                .padding(.top, DesignSystem.Spaces.one)
            }
        }
        .padding()
    }

    private var continueButtonBlock: some View {
        VStack {
            Button(action: continueAction) {
                Text(verbatim: L10n.Onboarding.Welcome.primaryButton)
            }
            .buttonStyle(.primaryButton)
            .accessibilityIdentifier(AccessibilityIdentifier.onboardingWelcomeContinue.rawValue)
            Button(L10n.Onboarding.Welcome.Updated.secondaryButton) {
                showLearnMore = true
            }
            .tint(Color.haPrimary)
            .buttonStyle(.secondaryButton)
        }
        .padding([.horizontal, .top], DesignSystem.Spaces.two)
        .background(Color(uiColor: .systemBackground))
    }
}

#Preview {
    NavigationStack {
        OnboardingWelcomeView(continueAction: {})
    }
}

#Preview("Previous app installed") {
    OnboardingWelcomeView(continueAction: {}, transferAction: {})
}
