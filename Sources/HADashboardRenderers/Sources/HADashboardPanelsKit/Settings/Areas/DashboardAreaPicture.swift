import HADashboardUIKit
import SwiftUI

/// An area's picture, small, as the rows of the areas page show it: the picture the user gave
/// the area, else its icon.
struct DashboardAreaPicture: View {
    @EnvironmentObject private var context: DashboardContext
    let area: DashboardArea
    @State private var picture: UIImage?

    var body: some View {
        Group {
            if let picture {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFill()
                    .frame(width: DashboardConfigIcon.size, height: DashboardConfigIcon.size)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
            } else {
                DashboardConfigIcon(named: area.icon, fallback: .textureBoxIcon)
            }
        }
        .task(id: area.picture) {
            guard let path = area.picture, !path.isEmpty else {
                picture = nil
                return
            }
            picture = await context.loadImageData(.serverPath(path)).flatMap(UIImage.init(data:))
        }
    }
}

#Preview {
    DashboardAreaPicture(area: DashboardArea(areaId: "living_room", name: "Living room", icon: "mdi:sofa"))
        .environmentObject(DashboardConfigPreviewFixtures.context)
}
