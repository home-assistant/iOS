import SFSafeSymbols
import Shared
import SwiftUI

struct ThreadCredentialDetailsView: View {
    enum ActionButtonState {
        case standard
        case loading
        case success
        case error
    }

    @EnvironmentObject private var viewModel: ThreadCredentialsManagementViewModel
    @State private var actionButtonState: ActionButtonState = .standard
    private let feedbackGenerator = UINotificationFeedbackGenerator()

    let source: HAThreadNetworkConfig.Source
    let credential: ThreadCredential

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            infoRow(header: L10n.Thread.BorderAgentId.title, value: credential.borderAgentID)
            infoRow(header: L10n.Thread.NetworkKey.title, value: credential.networkKey)
            infoRow(header: L10n.Thread.ExtendedPanId.title, value: credential.extendedPANID)
            infoRow(header: L10n.Thread.ActiveOperationalDataSet.title, value: credential.activeOperationalDataSet)
            transferButton
        }
    }

    private var transferButton: some View {
        Button {
            feedbackGenerator.prepare()
            actionButtonState = .loading
            viewModel.transfer(credential, to: source == .HomeAssistant ? .Apple : .HomeAssistant) { success in
                defer {
                    resetActionButtonState()
                }

                if success {
                    actionButtonState = .success
                    feedbackGenerator.notificationOccurred(.success)
                } else {
                    actionButtonState = .error
                    feedbackGenerator.notificationOccurred(.error)
                }
            }
        } label: {
            switch actionButtonState {
            case .standard:
                Text(
                    source == .HomeAssistant ? L10n.Thread.TransterToApple.title : L10n.Thread.TransterToHomeassistant
                        .title
                )
            case .loading:
                ProgressView()
                    .progressViewStyle(.circular)
            case .success:
                Image(systemSymbol: .checkmarkCircle)
            case .error:
                Image(systemSymbol: .xmarkCircle)
            }
        }
        .buttonStyle(.plain)
        .disabled(actionButtonState != .standard)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(actionButtonbackgroundColor)
        .foregroundColor(.white)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one))
        .padding(.top)
    }

    private func resetActionButtonState() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            actionButtonState = .standard
        }
    }

    private var actionButtonbackgroundColor: some View {
        switch actionButtonState {
        case .standard, .loading:
            Color.haPrimary
        case .success:
            Color.green
        case .error:
            Color.red
        }
    }

    @ViewBuilder
    private func infoRow(header: String, value: String) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            VStack(alignment: .leading, spacing: 4) {
                Text(header)
                    .font(.footnote)
                    .foregroundColor(.gray)
                Text(value)
                    .textSelection(.enabled)
                    .lineLimit(1)
            }
            Spacer(minLength: .zero)
            // On iOS 27, touch and hold selects only part of a long value, so Copy there cuts the dataset short.
            Button {
                UIPasteboard.general.string = value
            } label: {
                Image(systemSymbol: .docOnDoc)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("\(L10n.copyLabel) \(header)")
        }
    }
}

#Preview {
    ThreadCredentialDetailsView(
        source: .Apple,
        credential: .init(
            networkName: "MyHOme987654",
            networkKey: "23456",
            extendedPANID: "23456",
            borderAgentID: "23456",
            macExtendedAddress: "123",
            activeOperationalDataSet: "2456",
            pskc: "23456",
            channel: 25,
            panID: "23456"
        )
    )
}
