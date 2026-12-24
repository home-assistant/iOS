import Shared
import SwiftUI

/// Asks which area this Apple TV is in: once after signing in, and again from the settings.
struct TVAreaPickerView: View {
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var focusedRow: TVAreaStore.Choice?

    let groups: [TVAreaGroup]
    /// What was chosen, which the remote starts on. `nil` when the user has not been asked.
    let selection: TVAreaStore.Choice?
    /// - Parameter areaId: `nil` for none of them.
    let choose: (_ areaId: String?) -> Void

    private static let iconSize = CGSize(width: 40, height: 40)
    private static let titleIconSize = CGSize(width: 200, height: 200)

    var body: some View {
        HStack(spacing: 100) {
            VStack(spacing: 28) {
                Image(uiImage: MaterialDesignIcons.sofaIcon.image(ofSize: Self.titleIconSize, color: .white))
                    .renderingMode(.template)
                    .foregroundStyle(Color(red: 0.09, green: 0.74, blue: 0.95))
                    .accessibilityHidden(true)
                Text(L10n.TvApp.Area.title)
                    .font(.system(size: 52, weight: .bold))
                Text(L10n.TvApp.Area.message)
                    .font(.system(size: 31))
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(groups) { group in
                        if let name = group.name ?? (groups.count > 1 ? L10n.TvApp.Area.others : nil) {
                            Text(name)
                                .font(.system(size: 27, weight: .semibold))
                                .foregroundStyle(.secondary)
                                .padding(.leading, 32)
                                .padding(.top, group == groups.first ? 0 : 24)
                                .accessibilityAddTraits(.isHeader)
                        }
                        ForEach(group.areas, id: \.areaId) { area in
                            TVSettingsRow(
                                title: area.name,
                                icon: icon(of: area),
                                isSelected: selection == .area(id: area.areaId)
                            ) {
                                choose(area.areaId)
                            }
                            .focused($focusedRow, equals: .area(id: area.areaId))
                        }
                    }
                    TVSettingsRow(
                        title: L10n.TvApp.Area.none,
                        isSelected: selection == TVAreaStore.Choice.none
                    ) {
                        choose(nil)
                    }
                    .focused($focusedRow, equals: TVAreaStore.Choice.none)
                    .padding(.top, 34)
                }
                // Room for the row in focus to grow.
                .padding(.horizontal, 30)
                .padding(.vertical, 60)
            }
            .scrollClipDisabled()
            .frame(maxWidth: .infinity)
            .focusSection()
        }
        .padding(.horizontal, 80)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // A full screen page has nothing behind it but the page it is over.
        .background {
            Color(white: colorScheme == .dark ? 0.07 : 0.98)
                .ignoresSafeArea()
        }
        .defaultFocus($focusedRow, selection ?? groups.first?.areas.first.map { .area(id: $0.areaId) })
    }

    private func icon(of area: DashboardArea) -> UIImage {
        MaterialDesignIcons(serversideValueNamed: area.icon ?? "", fallback: .textureBoxIcon)
            .image(ofSize: Self.iconSize, color: .white)
    }
}

#Preview {
    TVAreaPickerView(
        groups: TVAreaGroup.groups(
            floors: [DashboardFloor(floorId: "ground", name: "Ground floor")],
            areas: [
                DashboardArea(areaId: "living", name: "Living room", icon: "mdi:sofa", floorId: "ground"),
                DashboardArea(areaId: "garden", name: "Garden"),
            ]
        ),
        selection: .area(id: "living")
    ) { _ in }
}
