import HADashboardUIKit
import SwiftUI

/// Signing in to Home Assistant Cloud (`cloud-login-panel`, `cloud-login`): the account's address
/// and password, the code of a second factor when the account asks for one, and what to do when
/// another Home Assistant is signed in to it.
///
/// The password is held only while the form is up and goes nowhere but the request.
struct DashboardCloudLoginView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject var host: Host
    @ObservedObject var session: DashboardCloudSession
    let onForgotPassword: () -> Void
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    @State private var isInProgress = false
    @State private var hasTriedToSubmit = false
    @State private var isAskingCode = false
    @State private var code = ""
    @State private var otherInstance: CloudOtherInstance?
    /// The sheet of the other Home Assistant was left by signing in here.
    @State private var isLoggingInHere = false
    /// What was last sent, which the code of a second factor or signing in here goes on from.
    @State private var attempt = CloudLoginAttempt(email: "")
    @State private var isSayingPasswordChange = false

    private enum Constants {
        static var minimumPasswordLength: Int { 8 }
    }

    private var isEmailValid: Bool {
        CloudEmailAddress.isValid(email)
    }

    private var isPasswordValid: Bool {
        password.count >= Constants.minimumPasswordLength
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if let flash = session.flashMessage, !flash.isEmpty {
                    HAAlertView(flash, onDismiss: { session.flashMessage = nil })
                }
                HACard {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        DashboardCloudParagraph(cloud.signInLead)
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
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                            HAInput(
                                label: cloud.password,
                                text: $password,
                                isRequired: true,
                                type: .password,
                                isDisabled: isInProgress
                            )
                            if hasTriedToSubmit, !isPasswordValid {
                                HAInputHelperText(cloud.passwordError, isError: true)
                            }
                        }
                        HStack(spacing: DesignSystem.Spaces.one) {
                            Button(cloud.forgotPassword) {
                                forgotPassword()
                            }
                            .buttonStyle(.haCompact(.brand, appearance: .plain))
                            .disabled(isInProgress)
                            Spacer(minLength: .zero)
                            HAProgressButton(cloud.signIn, state: isInProgress ? .inProgress : .idle) {
                                submit()
                            }
                        }
                    }
                    .padding(DesignSystem.Spaces.two)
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
        .onDisappear {
            session.flashMessage = nil
        }
        .alert(cloud.totpTitle, isPresented: $isAskingCode) {
            TextField(cloud.totpCode, text: $code)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button(cloud.submit) {
                submitCode()
            }
            Button(cloud.cancel, role: .cancel) {
                submitCode(cancelled: true)
            }
        }
        .alert(cloud.passwordChangeRequired, isPresented: $isSayingPasswordChange) {
            Button(cloud.ok) {
                forgotPassword()
            }
        }
        .sheet(isPresented: Binding(
            get: { otherInstance != nil },
            set: { isPresented in
                if !isPresented, otherInstance != nil {
                    cancelLogInHere()
                }
            }
        ), onDismiss: {
            // Once the sheet is gone: the server may ask for a code next, in an alert.
            if isLoggingInHere {
                isLoggingInHere = false
                Task { await login(attempt.loggingInHere) }
            }
        }) {
            NavigationStack {
                DashboardCloudAlreadyConnectedView(
                    instance: otherInstance ?? CloudOtherInstance(),
                    onLogInHere: logInHere,
                    onClose: cancelLogInHere
                )
            }
            .modifier(host.surroundings())
        }
    }

    private func submit() {
        guard !isInProgress else {
            return
        }
        hasTriedToSubmit = true
        guard isEmailValid, isPasswordValid else {
            return
        }
        error = nil
        Task { await login(CloudLoginAttempt(email: email)) }
    }

    /// Signs in (`_login`): with the password, or with the code of the second factor once the
    /// account asked for it.
    private func login(_ attempt: CloudLoginAttempt, code: String? = nil) async {
        isInProgress = true
        self.attempt = attempt
        let request = code.map(attempt.request(code:)) ?? attempt.request(password: password)
        switch await host.cloudAccount(request) {
        case .success:
            password = ""
            session.email = ""
            isInProgress = false
            session.statusChanged()
        case let .failure(failure):
            await handle(failure, of: attempt)
        }
    }

    /// What the form does once the server refused (`_handleCloudLoginError`).
    private func handle(_ failure: VoiceServerError, of attempt: CloudLoginAttempt) async {
        let cloud = strings.cloud
        switch CloudLoginFailure(error: failure, email: attempt.email) {
        case .askCode:
            email = attempt.email
            code = ""
            isAskingCode = true
        case let .askToLogInHere(instance):
            email = attempt.email
            otherInstance = instance
        case .passwordChangeRequired:
            isInProgress = false
            isSayingPasswordChange = true
        case .retryLowercased:
            await login(attempt.lowercased)
        case let .code(code):
            fail(cloud.loginError(code))
        case let .message(message):
            fail(message ?? cloud.unknownErrorShort)
        }
    }

    private func fail(_ message: String) {
        isInProgress = false
        error = message
    }

    /// The code of the second factor was entered, or the prompt was left: without a code, the
    /// form says one is needed.
    private func submitCode(cancelled: Bool = false) {
        let entered = code.trimmingCharacters(in: .whitespaces)
        code = ""
        guard !cancelled, !entered.isEmpty else {
            fail(strings.cloud.loginError(.mfaRequired))
            return
        }
        Task { await login(attempt, code: entered) }
    }

    /// Signs in here though another Home Assistant is signed in, which disconnects that one: the
    /// connection is not checked this time.
    private func logInHere() {
        isLoggingInHere = true
        otherInstance = nil
    }

    private func cancelLogInHere() {
        otherInstance = nil
        isInProgress = false
        email = ""
        password = ""
        session.email = ""
    }

    private func forgotPassword() {
        session.flashMessage = nil
        session.email = CloudEmailAddress.trimmed(email)
        onForgotPassword()
    }
}

#Preview {
    NavigationStack {
        DashboardCloudLoginView(host: DashboardVoicePreviewHost(), session: DashboardCloudSession()) {}
    }
}
