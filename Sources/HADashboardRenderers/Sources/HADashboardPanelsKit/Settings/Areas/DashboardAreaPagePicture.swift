import HADashboardUIKit
import SwiftUI

/// The picture at the top of an area's page, as wide as the page's sections and as tall as it is
/// (`ha-config-area-page`), or the button that adds one where the page can change the area. Both
/// open the area's editor, where the picture is.
struct DashboardAreaPagePicture: View {
    @Environment(\.registriesStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let area: DashboardArea
    /// Opens the area's editor, `nil` for a page that only shows it.
    var onEdit: (() -> Void)?
    @State private var picture: UIImage?

    private var path: String? {
        area.picture.flatMap { $0.isEmpty ? nil : $0 }
    }

    var body: some View {
        Group {
            if path != nil {
                Section {
                    if let onEdit {
                        Button(action: onEdit) {
                            image
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(strings.areaEdit)
                    } else {
                        image
                    }
                }
                .listRowInsets(EdgeInsets())
            } else if let onEdit {
                Section {
                    Button(action: onEdit) {
                        Label {
                            Text(strings.areaAddPicture)
                        } icon: {
                            MaterialDesignIconsImage(icon: .imagePlusIcon, size: 24)
                        }
                    }
                }
            }
        }
        .task(id: path) {
            guard let path else {
                picture = nil
                return
            }
            picture = await context.loadImageData(.serverPath(path)).flatMap(UIImage.init(data:))
        }
    }

    @ViewBuilder
    private var image: some View {
        if let picture {
            Image(uiImage: picture)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .accessibilityLabel(area.name)
        } else {
            Color(uiColor: .secondarySystemFill)
                .aspectRatio(16 / 9, contentMode: .fit)
                .accessibilityLabel(area.name)
        }
    }
}

#Preview {
    List {
        DashboardAreaPagePicture(area: DashboardArea(areaId: "living_room", name: "Living room")) {}
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
