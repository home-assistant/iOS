import Shared
import SwiftUI

struct CameraStreamTypeBadge: View {
    let playerType: CameraPlayerType

    var body: some View {
        Text(verbatim: playerType.displayName)
            .font(DesignSystem.Font.caption2.weight(.semibold))
            .foregroundStyle(.primary)
            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
            .padding(.vertical, DesignSystem.Spaces.half)
            .haGlassBackground(in: Capsule(), isInteractive: false)
            .allowsHitTesting(false)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack(spacing: DesignSystem.Spaces.two) {
            CameraStreamTypeBadge(playerType: .webRTC)
            CameraStreamTypeBadge(playerType: .hls)
            CameraStreamTypeBadge(playerType: .mjpeg)
        }
    }
    .preferredColorScheme(.dark)
}
