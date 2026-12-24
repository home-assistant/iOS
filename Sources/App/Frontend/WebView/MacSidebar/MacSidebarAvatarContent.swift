import Shared
import SwiftUI

/// The user's profile picture in a circle, or their initial while there is none.
struct MacSidebarAvatarContent: View {
    let picture: UIImage?
    let title: String
    let size: CGFloat
    var accentColor: Color = .haPrimary

    var body: some View {
        Group {
            if let picture {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFill()
            } else {
                Circle()
                    .fill(accentColor)
                    .overlay(
                        Text(title.prefix(1).uppercased())
                            .font(.caption2.bold())
                            .foregroundStyle(FrontendColors.textPrimaryColor.color)
                    )
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

#Preview {
    MacSidebarAvatarContent(picture: nil, title: "Bruno", size: 28)
}
