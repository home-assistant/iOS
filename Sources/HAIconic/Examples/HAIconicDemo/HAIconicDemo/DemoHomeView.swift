import HAIconic
import SwiftUI

/// The demo's two tabs, the icon browser and the brand icons, sharing one icon style.
struct DemoHomeView: View {
    @State private var style = IconStyle()

    var body: some View {
        TabView {
            NavigationStack {
                IconBrowserView(style: $style)
            }
            .tabItem {
                Label {
                    Text("Icons")
                } icon: {
                    Image(uiImage: MaterialDesignIcons.shapeIcon.image(
                        ofSize: CGSize(width: 24, height: 24),
                        color: nil
                    )
                    .withRenderingMode(.alwaysTemplate))
                }
            }
            NavigationStack {
                BrandIconsView(style: $style)
            }
            .tabItem {
                Label {
                    Text("Brand icons")
                } icon: {
                    Image(uiImage: MaterialDesignIcons.homeAssistantIcon.image(
                        ofSize: CGSize(width: 24, height: 24),
                        color: nil
                    ).withRenderingMode(.alwaysTemplate))
                }
            }
        }
    }
}

#Preview {
    MaterialDesignIcons.register()
    return DemoHomeView()
}
