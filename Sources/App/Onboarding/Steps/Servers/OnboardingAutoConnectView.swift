import Shared
import SwiftUI

struct OnboardingAutoConnectView: View {
    let url: URL?
    let onConnect: () -> Void

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.three) {
                    Spacer()
                    Image(systemSymbol: .externaldriveConnectedToLineBelow)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 240, height: 100)
                        .foregroundStyle(.haPrimary)
                        .padding(.bottom, DesignSystem.Spaces.four)
                    Text(url?.absoluteString ?? "--")
                        .font(DesignSystem.Font.body.weight(.light))
                        .foregroundStyle(.secondary)
                        .screenCaptureProtected()
                    Button(action: onConnect) {
                        Text(L10n.Onboarding.Servers.AutoConnect.button)
                    }
                    .buttonStyle(.primaryButton)
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
                .padding(.bottom, DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        .ignoresSafeArea(.container, edges: verticalSizeClass == .compact ? [] : .horizontal)
    }
}

#Preview {
    OnboardingAutoConnectView(url: URL(string: "http://homeassistant.local:8123"), onConnect: {})
}
