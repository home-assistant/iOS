import HADashboardUI
import SwiftUI

/// A row of the updates page, as the system lists things: the update's picture, its device's
/// name, and where it is, what it installs and to which version, with how far an install is.
struct DashboardUpdateRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let row: UpdateRow
    @State private var picture: UIImage?

    private enum Constants {
        static let iconSize: CGFloat = 30
    }

    /// `ha-config-updates`' line: "Office ⸱ Firmware 2.0 (Skipped)".
    private var supporting: String {
        let update = [row.title, row.latestVersion].compactMap { $0 }.joined(separator: " ")
        let skipped = row.isSkipped ? " (\(strings.updatesSkipped))" : ""
        let area = row.hasArea ? "\(row.areaName ?? strings.updatesNoArea) ⸱ " : ""
        return area + update + skipped
    }

    var body: some View {
        let entity = context.states.entity(row.entityId)
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.name)
                    .foregroundStyle(Color(uiColor: .label))
                Text(supporting)
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            .lineLimit(2)
        } icon: {
            Group {
                if let picture {
                    Image(uiImage: picture)
                        .resizable()
                        .scaledToFit()
                } else {
                    MaterialDesignIconsImage(
                        icon: context.presenter.icon(entityId: row.entityId, entity: entity),
                        size: Constants.iconSize * 0.8
                    )
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
            .frame(width: Constants.iconSize, height: Constants.iconSize)
            .clipShape(RoundedRectangle(cornerRadius: 7))
        }
        .badge(installProgress)
        .task(id: entity?.attributes.dictionary["entity_picture"] as? String) {
            guard let path = entity?.attributes.dictionary["entity_picture"] as? String, !path.isEmpty else {
                picture = nil
                return
            }
            picture = await context.loadImageData(.serverPath(path)).flatMap(UIImage.init(data:))
        }
    }

    /// How far an install is, at the end of the row, as the frontend's progress ring says it.
    private var installProgress: Text? {
        guard row.isInstalling else {
            return nil
        }
        if let progress = row.progress {
            return Text(progress / 100, format: .percent.precision(.fractionLength(0)))
        }
        return Text(strings.updatesInstalling)
    }
}

#Preview {
    List {
        DashboardUpdateRow(row: UpdateRow(
            entityId: "update.bulb",
            name: "Desk bulb",
            areaName: "Office",
            hasArea: true,
            title: "Firmware",
            latestVersion: "2.0",
            isInstalling: true,
            progress: 40
        ))
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
