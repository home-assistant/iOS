import Shared
import SwiftUI

/// A reusable screen scaffold for onboarding-style pages:
/// - Illustration at the top
/// - Big, centered title
/// - One or two body paragraphs
/// - Optional developer-injected content below the description
/// - Optional list of selectable choices (radio-style)
/// - Optional informational callout below choices
/// - Bottom area with primary button and optional secondary button
public struct BaseOnboardingView<Illustration: View, Content: View>: View, KeyboardReadable {
    @State private var isKeyboardVisible = false
    @Environment(\.disableOnboardingPrimaryAction) private var disablePrimaryAction
    @Environment(\.onboardingVerticalBarPrimarySymbol) private var verticalBarPrimarySymbol
    @Environment(\.onboardingAssumesVerticalBar) private var assumesVerticalBar
    @State private var hasVerticalBar = false

    // MARK: - Inputs

    private let illustration: () -> Illustration
    private let title: String
    private let primaryDescription: String
    private let secondaryDescription: String?

    // Optional injected content placed below the secondary description
    private let content: (() -> Content)?

    private let primaryActionTitle: String
    private let primaryAction: () -> Void
    private let primaryActionIdentifier: String?

    private let secondaryActionTitle: String?
    private let secondaryAction: (() -> Void)?
    private let secondaryActionIdentifier: String?
    private let secondaryActionConfirmation: BaseOnboardingConfirmation?
    @State private var showsSecondaryConfirmation = false

    // Layout tuning
    private let verticalSpacing: CGFloat
    private let maxContentWidth: CGFloat = Sizes.maxWidthForLargerScreens
    private let bottomAnchor = "bottom-anchor"

    // MARK: - Inits

    /// Iinitializer that accepts custom content below the descriptions.
    public init(
        @ViewBuilder illustration: @escaping () -> Illustration,
        title: String,
        primaryDescription: String,
        secondaryDescription: String? = nil,
        @ViewBuilder content: @escaping () -> Content,
        primaryActionTitle: String,
        primaryAction: @escaping () -> Void,
        primaryActionIdentifier: String? = nil,
        secondaryActionTitle: String? = nil,
        secondaryAction: (() -> Void)? = nil,
        secondaryActionIdentifier: String? = nil,
        secondaryActionConfirmation: BaseOnboardingConfirmation? = nil,
        illustrationTopPadding: CGFloat = DesignSystem.Spaces.four,
        verticalSpacing: CGFloat = DesignSystem.Spaces.three
    ) {
        self.illustration = illustration
        self.title = title
        self.primaryDescription = primaryDescription
        self.secondaryDescription = secondaryDescription
        self.content = content
        self.primaryActionTitle = primaryActionTitle
        self.primaryAction = primaryAction
        self.primaryActionIdentifier = primaryActionIdentifier
        self.secondaryActionTitle = secondaryActionTitle
        self.secondaryAction = secondaryAction
        self.secondaryActionIdentifier = secondaryActionIdentifier
        self.secondaryActionConfirmation = secondaryActionConfirmation
        self.verticalSpacing = verticalSpacing
    }

    /// No custom content initializer.
    public init(
        @ViewBuilder illustration: @escaping () -> Illustration,
        title: String,
        primaryDescription: String,
        secondaryDescription: String? = nil,
        primaryActionTitle: String,
        primaryAction: @escaping () -> Void,
        primaryActionIdentifier: String? = nil,
        secondaryActionTitle: String? = nil,
        secondaryAction: (() -> Void)? = nil,
        secondaryActionIdentifier: String? = nil,
        secondaryActionConfirmation: BaseOnboardingConfirmation? = nil,
        illustrationTopPadding: CGFloat = DesignSystem.Spaces.four,
        verticalSpacing: CGFloat = DesignSystem.Spaces.three
    ) where Content == EmptyView {
        self.illustration = illustration
        self.title = title
        self.primaryDescription = primaryDescription
        self.secondaryDescription = secondaryDescription
        self.content = nil
        self.primaryActionTitle = primaryActionTitle
        self.primaryAction = primaryAction
        self.primaryActionIdentifier = primaryActionIdentifier
        self.secondaryActionTitle = secondaryActionTitle
        self.secondaryAction = secondaryAction
        self.secondaryActionIdentifier = secondaryActionIdentifier
        self.secondaryActionConfirmation = secondaryActionConfirmation
        self.verticalSpacing = verticalSpacing
    }

    // MARK: - Body

    public var body: some View {
        ScrollView {
            ScrollViewReader { proxy in
                VStack(spacing: verticalSpacing) {
                    Group {
                        if let image = illustration() as? Image {
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(height: 130)
                                .frame(maxWidth: .infinity, alignment: .center)
                        } else {
                            illustration()
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                    .padding(.top, DesignSystem.Spaces.two)

                    Text(title)
                        .font(DesignSystem.Font.largeTitle.bold())
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, DesignSystem.Spaces.two)

                    VStack(spacing: DesignSystem.Spaces.two) {
                        Text(primaryDescription)
                            .font(DesignSystem.Font.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        if let secondaryDescription {
                            Text(secondaryDescription)
                                .font(DesignSystem.Font.body)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }

                        if let content {
                            content()
                        }
                    }
                    .padding(.horizontal, DesignSystem.Spaces.two)

                    Spacer(minLength: DesignSystem.Spaces.four)

                    // Bottom anchor to scroll when keyboard appears
                    Text("")
                        .frame(height: 100)
                        .id(bottomAnchor)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .frame(maxWidth: maxContentWidth)
                .onChange(of: isKeyboardVisible) { newValue in
                    if newValue {
                        proxy.scrollTo(bottomAnchor)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) {
            if !showsActionsInVerticalBar {
                bottomActions
            }
        }
        .background(Color(uiColor: .systemBackground))
        .background {
            if verticalBarPrimarySymbol != nil {
                VerticalBarObserver(hasVerticalBar: $hasVerticalBar)
                    .ignoresSafeArea()
            }
        }
        .toolbar {
            if showsActionsInVerticalBar {
                verticalBarActions
            }
        }
        .onReceive(keyboardPublisher) { newIsKeyboardVisible in
            isKeyboardVisible = newIsKeyboardVisible
        }
    }

    // MARK: - Vertical bar actions

    private var showsActionsInVerticalBar: Bool {
        (hasVerticalBar || assumesVerticalBar) && verticalBarPrimarySymbol != nil
    }

    @ToolbarContentBuilder
    private var verticalBarActions: some ToolbarContent {
        if let secondaryActionTitle, let secondaryAction {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: secondaryAction) {
                    Label(secondaryActionTitle, systemSymbol: .questionmark)
                }
                .accessibilityIdentifier(secondaryActionIdentifier ?? "")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            if #available(iOS 26.0, *) {
                verticalBarPrimaryButton
            }
        }
    }

    @available(iOS 26.0, *)
    private var verticalBarPrimaryButton: some View {
        Button(action: primaryAction) {
            Label(primaryActionTitle, systemSymbol: verticalBarPrimarySymbol ?? .chevronForward)
        }
        .buttonStyle(.glassProminent)
        .tint(Color.haPrimary)
        .disabled(disablePrimaryAction)
        .accessibilityIdentifier(primaryActionIdentifier ?? "")
    }

    // MARK: - Bottom actions

    @ViewBuilder
    private var bottomActions: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            Button(action: primaryAction) {
                Text(primaryActionTitle)
            }
            .buttonStyle(.primaryButton)
            .disabled(disablePrimaryAction)
            .accessibilityIdentifier(primaryActionIdentifier ?? "")

            if let secondaryActionTitle, let secondaryAction {
                Button {
                    if secondaryActionConfirmation != nil {
                        showsSecondaryConfirmation = true
                    } else {
                        secondaryAction()
                    }
                } label: {
                    Text(secondaryActionTitle)
                }
                .buttonStyle(.secondaryButton)
                .tint(Color.haPrimary)
                .accessibilityIdentifier(secondaryActionIdentifier ?? "")
                .confirmationDialog(
                    secondaryActionConfirmation?.title ?? "",
                    isPresented: $showsSecondaryConfirmation,
                    titleVisibility: .visible
                ) {
                    if let secondaryActionConfirmation {
                        Button(
                            secondaryActionConfirmation.confirmTitle,
                            role: secondaryActionConfirmation.confirmRole
                        ) {
                            secondaryActionConfirmation.action()
                        }
                        .accessibilityIdentifier(secondaryActionConfirmation.confirmIdentifier ?? "")
                    }
                } message: {
                    Text(secondaryActionConfirmation?.message ?? "")
                }
            }
        }
        .padding(.bottom, Current.isCatalyst ? DesignSystem.Spaces.two : DesignSystem.Spaces.one)
        .frame(maxWidth: Sizes.maxWidthForLargerScreens)
        .padding([.horizontal, .top], DesignSystem.Spaces.two)
        .background(Color(uiColor: .systemBackground).opacity(0.95))
    }
}

// MARK: - Previews

#Preview("Location permission example (simple)") {
    NavigationView {
        BaseOnboardingView(
            illustration: {
                Image(.Onboarding.world)
            },
            title: "Use this device's location for automations",
            primaryDescription: "Location sharing enables powerful automations, such as turning off the heating when you leave home. This option shares the device’s location only with your Home Assistant system.",
            secondaryDescription: "This data stays in your home and is never sent to third parties. It also helps strengthen the security of your connection to Home Assistant.",
            primaryActionTitle: "Share my location",
            primaryAction: {},
            secondaryActionTitle: "Do not share my location",
            secondaryAction: {}
        )
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("With injected content") {
    NavigationView {
        BaseOnboardingView(
            illustration: {
                Image(.Onboarding.world)
            },
            title: "Use this device's location for automations",
            primaryDescription: "Location sharing enables powerful automations.",
            secondaryDescription: "This data stays in your home and is never sent to third parties.",
            content: {
                VStack(spacing: DesignSystem.Spaces.one) {
                    Toggle(isOn: .constant(true)) {
                        Text("Also share precise location")
                    }
                    .toggleStyle(.switch)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Text("You can change this later in Settings.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: DesignSystem.List.rowMaxWidth)
            },
            primaryActionTitle: "Share my location",
            primaryAction: {},
            secondaryActionTitle: "Do not share my location",
            secondaryAction: {}
        )
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Actions in a vertical bar") {
    NavigationStack {
        BaseOnboardingView(
            illustration: {
                Image(.Onboarding.lock)
            },
            title: "What is your home network?",
            primaryDescription: "For the best experience, Home Assistant needs to know when you're connected to your home network.",
            primaryActionTitle: "Next",
            primaryAction: {},
            secondaryActionTitle: "Learn more",
            secondaryAction: {}
        )
        .onboardingActionsInVerticalBar()
        .environment(\.onboardingAssumesVerticalBar, true)
    }
}
