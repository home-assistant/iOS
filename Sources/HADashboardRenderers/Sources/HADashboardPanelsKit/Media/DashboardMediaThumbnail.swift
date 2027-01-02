import HADashboardUIKit
import SwiftUI

/// An item's picture, read from the server, or its class's icon while there is none.
struct DashboardMediaThumbnail: View {
    @EnvironmentObject private var context: DashboardContext
    let path: String?
    let icon: MaterialDesignIcons
    /// Whether the picture is fitted with a margin rather than filling: an integration's logo, as
    /// the frontend shows an app's or a folder's (`centered-image`).
    var isCentered = false
    @State private var image: UIImage?

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.haDisabled.opacity(0.2)
                if let image {
                    if isCentered {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .padding(.horizontal, DesignSystem.Spaces.one)
                    } else {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
                } else {
                    // As large as the frontend draws it: four tenths of the picture's side.
                    MaterialDesignIconsImage(icon: icon, size: min(proxy.size.width, proxy.size.height) * 0.4)
                        .haTextStyle(.secondary)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .clipped()
        .task(id: path) {
            guard let path, !path.isEmpty else {
                image = nil
                return
            }
            let loaded = await context.loadImageData(.serverPath(path)).flatMap(UIImage.init(data:))
            if !Task.isCancelled {
                image = loaded
            }
        }
    }
}

#Preview {
    DashboardMediaThumbnail(path: nil, icon: .albumIcon)
        .frame(width: 120, height: 120)
        .environmentObject(DashboardPreviewFixtures.context)
}
