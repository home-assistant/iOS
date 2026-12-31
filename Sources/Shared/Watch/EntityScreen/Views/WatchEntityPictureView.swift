import SwiftUI

/// The screen that is a picture: cover art, or what a camera sees. Until the picture is there, and
/// for players that have none, the entity's icon stands in on its colour.
struct WatchEntityPictureView: View {
    let picture: WatchEntityPicture
    var image: UIImage?

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scale = WatchEntityScreenView.scale(forWidth: size.width)
            ZStack(alignment: .bottomLeading) {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: size.width, height: size.height)
                        .clipped()
                } else {
                    LinearGradient(
                        colors: [picture.color, picture.color.opacity(0.35)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .background(.black)
                    if let icon = picture.icon {
                        WatchEntityIcon(icon: icon, size: 120 * scale)
                            .foregroundStyle(.white.opacity(0.16))
                            .frame(width: size.width, height: size.height)
                    }
                }
                LinearGradient(
                    colors: [.black.opacity(0.5), .clear, .black.opacity(picture.title == nil ? 0.3 : 0.75)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                VStack(alignment: .leading, spacing: 0) {
                    if let title = picture.title {
                        Text(verbatim: title)
                            .font(.system(size: 24 * scale, weight: .semibold))
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                    }
                    if let subtitle = picture.subtitle {
                        Text(verbatim: subtitle).font(.system(size: 17 * scale, weight: .medium)).opacity(0.8)
                            .lineLimit(1)
                    }
                    if let progress = picture.progress {
                        Capsule()
                            .fill(.white.opacity(0.3))
                            .frame(height: 4)
                            .overlay(alignment: .leading) {
                                GeometryReader { bar in
                                    Capsule().fill(.white).frame(width: bar.size.width * progress)
                                }
                            }
                            .padding(.top, 8 * scale)
                            .accessibilityHidden(true)
                    }
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16 * scale)
                .padding(.bottom, 64 * scale)
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    WatchEntityPictureView(picture: .init(
        icon: .musicIcon,
        title: "Blue in Green",
        subtitle: "Miles Davis",
        progress: 0.34,
        color: .blue
    ))
    .frame(width: 208, height: 248)
}
