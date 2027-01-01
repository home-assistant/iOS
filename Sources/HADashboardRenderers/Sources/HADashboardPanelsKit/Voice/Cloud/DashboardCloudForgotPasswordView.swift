import HADashboardUIKit
import SwiftUI

/// Asking for the e-mail that resets the account's password (`cloud-forgot-password`,
/// `cloud-forgot-password-card`). Once sent, the sign-in page says to look for it.
struct DashboardCloudForgotPasswordView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject var host: Host
    @ObservedObject var session: DashboardCloudSession
    /// The e-mail was sent: leads to the sign-in page.
    let onDone: () -> Void
    @State private var email = ""
    @State private var error: String?
    @State private var isInProgress = false
    @State private var hasTriedToSubmit = false

    private var isEmailValid: Bool {
        CloudEmailAddress.isValid(email)
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                DashboardCloudCard(title: cloud.forgotSubtitle) {
                    DashboardCloudParagraph(cloud.forgotInstructions)
                    if let error {
                        HAAlertView(error, alertType: .error)
                    }
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        HAInput(
                            label: cloud.email,
                            text: $email,
                            isRequired: true,
                            type: .email,
                            isDisabled: isInProgress
                        )
                        if hasTriedToSubmit, !isEmailValid {
                            HAInputHelperText(cloud.emailError, isError: true)
                        }
                    }
                } actions: {
                    HAProgressButton(cloud.forgotSend, state: isInProgress ? .inProgress : .idle) {
                        submit()
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            if email.isEmpty {
                email = session.email
            }
        }
    }

    private func submit() {
        guard !isInProgress else {
            return
        }
        hasTriedToSubmit = true
        guard isEmailValid else {
            return
        }
        error = nil
        Task { await reset(email: CloudEmailAddress.trimmed(email)) }
    }

    /// Asks for the e-mail (`_resetPassword`): again in lower case for an address typed with
    /// capitals that is not known that way.
    private func reset(email: String) async {
        isInProgress = true
        switch await host.cloudAccount(.cloudForgotPassword(email: email)) {
        case .success:
            isInProgress = false
            session.email = email
            session.flashMessage = strings.cloud.forgotCheckEmail
            onDone()
        case let .failure(failure):
            isInProgress = false
            if CloudLoginErrorCode(code: failure.code) == .userNotFound, email != email.lowercased() {
                await reset(email: email.lowercased())
            } else {
                error = failure.message.flatMap { $0.isEmpty ? nil : $0 } ?? strings.cloud.unknownErrorShort
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCloudForgotPasswordView(host: DashboardVoicePreviewHost(), session: DashboardCloudSession()) {}
    }
}
