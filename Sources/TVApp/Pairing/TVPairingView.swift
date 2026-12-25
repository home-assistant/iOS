import Shared
import SwiftUI

/// The first thing an Apple TV that is not signed in shows: a QR code, and what to do with it.
struct TVPairingView: View {
    @EnvironmentObject private var session: TVSession
    @StateObject private var model = TVPairingModel()

    /// Why the TV is back here, when it was signed in before.
    var notice: String?

    var body: some View {
        HStack(spacing: 120) {
            VStack(alignment: .leading, spacing: 44) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 110)
                    .accessibilityHidden(true)
                Text(L10n.TvApp.Pairing.title)
                    .font(.system(size: 64, weight: .bold))
                VStack(alignment: .leading, spacing: 28) {
                    TVPairingStepView(number: 1, text: L10n.TvApp.Pairing.stepNetwork)
                    TVPairingStepView(number: 2, text: L10n.TvApp.Pairing.stepScan)
                    TVPairingStepView(number: 3, text: L10n.TvApp.Pairing.stepSignIn)
                }
                if let message = model.failure ?? notice {
                    Text(message)
                        .font(.system(size: 29, weight: .medium))
                        .foregroundStyle(.orange)
                }
            }
            .frame(maxWidth: 860, alignment: .leading)
            TVPairingCodeView(state: model.state)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [Color(red: 0.02, green: 0.16, blue: 0.24), Color(red: 0.01, green: 0.05, blue: 0.09)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
        .task {
            await model.run { info, token, certificate in
                session.signIn(info, token: token, certificate: certificate)
            }
        }
    }
}

#Preview {
    TVPairingView(notice: "You were signed out of Home.")
        .environmentObject(TVSession())
}
