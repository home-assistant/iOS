import Shared
import SwiftUI

/// The home when the TV is signed in, the QR code when it is not.
struct TVRootView: View {
    @EnvironmentObject private var session: TVSession

    var body: some View {
        if let home = session.home {
            TVHomeView(model: home)
                .id(home.server.identifier)
        } else {
            TVPairingView(notice: session.notice)
        }
    }
}

#Preview {
    TVRootView()
        .environmentObject(TVSession())
}
