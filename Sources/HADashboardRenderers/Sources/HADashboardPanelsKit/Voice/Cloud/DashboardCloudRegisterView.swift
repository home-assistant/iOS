import HADashboardUIKit
import SwiftUI

/// Signing up for Home Assistant Cloud (`cloud-register`, `cloud-register-card`): the form that
/// makes the account, then the wait for its e-mail address to be confirmed, after which the server
/// signs in on its own.
///
/// The password is held only while the form is up and goes nowhere but the request.
struct DashboardCloudRegisterView<Host: DashboardVoiceHost>: View {
    /// Which of the card's two faces is shown whatever the status says, until the status catches
    /// up with what was just done (`_override`).
    private enum Face {
        case form
        case confirm
    }

    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject var host: Host
    @ObservedObject var session: DashboardCloudSession
    /// The account that waits to be confirmed, as the status says.
    let autoLogin: CloudAutoLogin?
    let onSignIn: () -> Void
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    @State private var success: String?
    @State private var notice: String?
    @State private var isRegistering = false
    @State private var isResending = false
    @State private var isAttempting = false
    @State private var hasTriedToSubmit = false
    @State private var registeredEmail = ""
    @State private var override: Face?

    private enum Constants {
        static var minimumPasswordLength: Int { 8 }
        static var iconSize: CGFloat { 48 }
    }

    private var isConfirming: Bool {
        override.map { $0 == .confirm } ?? (autoLogin != nil)
    }

    private var pendingEmail: String {
        registeredEmail.isEmpty ? autoLogin?.email ?? "" : registeredEmail
    }

    /// Why signing in on its own failed, once the status says it did. The frontend reads the
    /// reason from the integration's translations; here it is the frontend's own sentence.
    private var autoLoginError: String? {
        isConfirming && autoLogin?.failed != nil ? strings.cloud.registerAutoLoginFailed : nil
    }

    private var isEmailValid: Bool {
        CloudEmailAddress.isValid(email)
    }

    private var isPasswordValid: Bool {
        password.count >= Constants.minimumPasswordLength
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if isConfirming {
                    confirmation
                } else {
                    form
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
        .onChange(of: autoLogin) { autoLogin in
            // The status caught up with what was done here: it decides again.
            if override == (autoLogin != nil ? .confirm : .form) {
                override = nil
            }
        }
    }

    private var form: some View {
        let cloud = strings.cloud
        return HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text(cloud.registerCreateAccount)
                    .font(DesignSystem.Font.title2)
                    .accessibilityAddTraits(.isHeader)
                DashboardCloudParagraph(cloud.registerInformation)
                if let error {
                    HAAlertView(error, alertType: .error)
                }
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    HAInput(
                        label: cloud.registerEmail,
                        text: $email,
                        isRequired: true,
                        type: .email,
                        isDisabled: isRegistering
                    )
                    if hasTriedToSubmit, !isEmailValid {
                        HAInputHelperText(cloud.emailError, isError: true)
                    }
                }
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    HAInput(
                        label: cloud.password,
                        text: $password,
                        isRequired: true,
                        type: .password,
                        isDisabled: isRegistering
                    )
                    if hasTriedToSubmit, !isPasswordValid {
                        HAInputHelperText(cloud.passwordError, isError: true)
                    }
                }
                HAMarkdownText(cloud.registerTerms)
                    .font(DesignSystem.Font.footnote)
                    .foregroundStyle(.secondary)
                HStack(spacing: DesignSystem.Spaces.one) {
                    Button(cloud.registerSignInInstead) {
                        signInInstead()
                    }
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
                    .disabled(isRegistering)
                    Spacer(minLength: .zero)
                    HAProgressButton(cloud.registerStartTrial, state: isRegistering ? .inProgress : .idle) {
                        register()
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
    }

    @ViewBuilder
    private var confirmation: some View {
        let cloud = strings.cloud
        HACard {
            VStack(alignment: .center, spacing: DesignSystem.Spaces.two) {
                if let autoLoginError {
                    HAAlertView(autoLoginError, alertType: .error)
                }
                if let error {
                    HAAlertView(error, alertType: .error)
                }
                if let success {
                    HAAlertView(success, alertType: .success)
                }
                if let notice {
                    HAAlertView(notice, alertType: .info)
                }
                MaterialDesignIconsImage(icon: .emailCheckOutlineIcon, size: Constants.iconSize)
                    .foregroundStyle(Color.haPrimary)
                    .accessibilityHidden(true)
                Text(cloud.registerCheckEmail)
                    .font(DesignSystem.Font.title2)
                    .accessibilityAddTraits(.isHeader)
                Text(cloud.registerConfirmBody(pendingEmail))
                    .font(DesignSystem.Font.body)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                if autoLoginError == nil {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        ProgressView()
                            .controlSize(.small)
                        Text(cloud.registerWaiting)
                            .font(DesignSystem.Font.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                HStack(spacing: DesignSystem.Spaces.one) {
                    Button(cloud.cancel) {
                        cancelPending()
                    }
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
                    Spacer(minLength: .zero)
                    if autoLoginError == nil {
                        HAProgressButton(cloud.registerClickedConfirm, state: isAttempting ? .inProgress : .idle) {
                            attemptNow()
                        }
                    } else {
                        Button(cloud.signIn) {
                            signInInstead()
                        }
                        .buttonStyle(.haCompact())
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity)
        }
        if autoLoginError == nil {
            VStack(spacing: DesignSystem.Spaces.half) {
                Text(cloud.registerNothingArrived)
                    .font(DesignSystem.Font.footnote)
                    .foregroundStyle(.secondary)
                Button(cloud.registerResend) {
                    resend()
                }
                .buttonStyle(.linkButton)
                .disabled(isResending)
            }
            .frame(maxWidth: .infinity)
        }
    }

    /// Makes the account (`_handleRegister`): its address in lower case, as the frontend sends it.
    private func register() {
        guard !isRegistering else {
            return
        }
        hasTriedToSubmit = true
        guard isEmailValid, isPasswordValid else {
            return
        }
        let address = CloudEmailAddress.trimmed(email).lowercased()
        isRegistering = true
        error = nil
        Task {
            let answer = await host.cloudAccount(.cloudRegister(email: address, password: password))
            isRegistering = false
            password = ""
            if case let .failure(failure) = answer {
                error = failure.message.flatMap { $0.isEmpty ? nil : $0 } ?? strings.cloud.unknownError
                return
            }
            registeredEmail = address
            override = .confirm
            success = nil
            notice = nil
            session.email = address
            session.isAutoLoginCancelled = false
            session.statusChanged()
        }
    }

    private func signInInstead() {
        session.email = isConfirming ? pendingEmail : email
        if isConfirming {
            cancelPending()
        }
        onSignIn()
    }

    /// Gives up waiting (`_handleCancelPending`, `cloud-cancel-auto-login`): back to the form, and
    /// the server is told to stop.
    private func cancelPending() {
        override = .form
        registeredEmail = ""
        error = nil
        success = nil
        notice = nil
        session.isAutoLoginCancelled = true
        Task {
            _ = await host.voice(.cancelCloudAutoLogin)
            session.statusChanged()
        }
    }

    private func attemptNow() {
        guard !isAttempting else {
            return
        }
        isAttempting = true
        Task {
            let answer = await host.voice(.attemptCloudAutoLogin)
            isAttempting = false
            switch answer {
            case .success:
                notice = strings.cloud.registerChecking
                session.statusChanged()
            case let .failure(failure):
                notice = failure.message ?? strings.cloud.unknownError
            }
        }
    }

    private func resend() {
        guard !isResending else {
            return
        }
        error = nil
        success = nil
        isResending = true
        Task {
            let answer = await host.voice(.resendCloudAutoLoginConfirmation)
            isResending = false
            switch answer {
            case .success:
                success = strings.cloud.registerVerificationSent
            case let .failure(failure):
                error = failure.message ?? strings.cloud.unknownError
            }
        }
    }
}

#Preview("Form") {
    NavigationStack {
        DashboardCloudRegisterView(
            host: DashboardVoicePreviewHost(),
            session: DashboardCloudSession(),
            autoLogin: nil,
            onSignIn: {}
        )
    }
}

#Preview("Waiting") {
    NavigationStack {
        DashboardCloudRegisterView(
            host: DashboardVoicePreviewHost(),
            session: DashboardCloudSession(),
            autoLogin: CloudAutoLogin(email: "paulus@example.com"),
            onSignIn: {}
        )
    }
}
