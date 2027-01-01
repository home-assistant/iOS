import AVKit
import HADashboardUIKit
import SwiftUI

/// What plays on this device: a player for sound and video, or the picture, in a sheet of its own.
struct DashboardMediaLocalPlayer: View {
    @Environment(\.dismiss) private var dismiss
    let item: DashboardMediaLocalItem
    @State private var player: AVPlayer?

    var body: some View {
        NavigationStack {
            Group {
                if item.isImage {
                    AsyncImage(url: item.url) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                } else {
                    VideoPlayer(player: player)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(item.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        dismiss()
                    }
                }
            }
        }
        // On black, as a player is.
        .environment(\.colorScheme, .dark)
        .onAppear {
            guard !item.isImage else {
                return
            }
            let player = AVPlayer(url: item.url)
            self.player = player
            player.play()
        }
        .onDisappear {
            player?.pause()
        }
    }
}

#Preview {
    if let url = URL(string: "https://example.com/sound.mp3") {
        DashboardMediaLocalPlayer(item: DashboardMediaLocalItem(title: "Sunrise", url: url, isImage: false))
    }
}
