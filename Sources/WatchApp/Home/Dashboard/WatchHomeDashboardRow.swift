import SFSafeSymbols
import Shared
import SwiftUI

/// The row of the home screen that opens a server's home dashboard, for those who fill the screen with
/// items of their own.
struct WatchHomeDashboardRow: View {
    @Environment(\.watchNavigate) private var navigate
    let serverId: String
    /// The server's name, shown when there is more than one.
    var subtitle: String?

    var body: some View {
        Button {
            navigate(.homeDashboard(serverId: serverId, viewPath: NativeHomePath.overview))
        } label: {
            WatchHomeItemLabel(
                name: L10n.Watch.Home.Dashboard.title,
                subtitle: subtitle,
                textColor: .white,
                icon: {
                    VStack {
                        Image(uiImage: MaterialDesignIcons.homeIcon.image(
                            ofSize: .init(width: 22, height: 22),
                            color: .haPrimary
                        ))
                        .padding()
                    }
                    .watchRowIconContainer(color: .haPrimary, showsCircle: false)
                },
                accessory: {
                    Image(systemSymbol: .chevronRight)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            )
        }
        .frame(maxWidth: .infinity)
        .watchHomeItemRowStyle(tint: nil)
    }
}

#Preview {
    MaterialDesignIcons.register()
    return List {
        WatchHomeDashboardRow(serverId: "1")
        WatchHomeDashboardRow(serverId: "2", subtitle: "Beach house")
    }
}
