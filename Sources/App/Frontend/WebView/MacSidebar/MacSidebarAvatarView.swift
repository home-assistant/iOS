import HAKit
import Shared
import SwiftUI

struct MacSidebarAvatarView: View {
    let server: Server
    let title: String
    let user: HAResponseCurrentUser?
    let size: CGFloat
    var accentColor: Color = .haPrimary

    @State private var profilePicture: UIImage?

    var body: some View {
        MacSidebarAvatarContent(picture: profilePicture, title: title, size: size, accentColor: accentColor)
            .onAppear { loadProfilePicture() }
            .onChange(of: user?.id) { _ in loadProfilePicture() }
    }

    private func loadProfilePicture() {
        guard let api = Current.api(for: server) else { return }
        api.cachedProfilePicture { image in
            if profilePicture == nil {
                profilePicture = image
            }
        }
        guard let user else { return }
        api.profilePicture(for: user) { image in
            profilePicture = image
        }
    }
}

#Preview {
    MacSidebarAvatarView(server: ServerFixture.standard, title: "Bruno", user: nil, size: 20)
}
