import HADesignSystemKit
import SFSafeSymbols
import Shared
import SwiftUI

struct CameraMuteButton: View {
    static let size: CGFloat = 44

    let isMuted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemSymbol: isMuted ? .speakerSlashFill : .speakerWave2Fill)
                .font(DesignSystem.Font.body.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(width: Self.size, height: Self.size)
                .haGlassBackground(in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isMuted ? L10n.Component.MediaControl.unmute : L10n.Component.MediaControl.mute)
    }
}

#if DEBUG
#Preview("Muted") {
    CameraMuteButton(isMuted: true, action: {})
        .padding()
        .background(LinearGradient(colors: [.gray, .black], startPoint: .top, endPoint: .bottom))
}

#Preview("Unmuted") {
    CameraMuteButton(isMuted: false, action: {})
        .padding()
        .background(LinearGradient(colors: [.gray, .black], startPoint: .top, endPoint: .bottom))
}
#endif
