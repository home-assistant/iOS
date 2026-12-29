import Shared
import SwiftUI

/// The QR code, or what is happening while there is none to show.
struct TVPairingCodeView: View {
    let state: TVPairingModel.State

    private static let size: CGFloat = 600

    var body: some View {
        ZStack {
            switch state {
            case .preparing:
                ProgressView()
            case let .waiting(link):
                if let code = QRCode.image(of: link) {
                    Image(uiImage: code)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        // The quiet zone scanners look for around a code.
                        .padding(44)
                        .background(.white)
                        .accessibilityLabel(L10n.TvApp.Pairing.code)
                }
            case let .signingIn(serverName):
                VStack(spacing: 32) {
                    ProgressView()
                    Text(L10n.TvApp.Pairing.signingIn(serverName))
                        .font(.system(size: 33, weight: .medium))
                        .multilineTextAlignment(.center)
                }
                .padding(44)
            case .noNetwork:
                VStack(spacing: 32) {
                    MaterialIcon(icon: .wifiOffIcon, size: 110)
                    Text(L10n.TvApp.Pairing.noNetwork)
                        .font(.system(size: 33, weight: .medium))
                        .multilineTextAlignment(.center)
                }
                .padding(44)
            }
        }
        .frame(width: Self.size, height: Self.size)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
    }
}

#Preview {
    TVPairingCodeView(state: .waiting(link: "https://www.home-assistant.io/get-mobile-app"))
}
