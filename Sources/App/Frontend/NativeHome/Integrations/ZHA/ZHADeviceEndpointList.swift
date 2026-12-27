import HADashboardPanelsKit
import SwiftUI

/// The endpoints a Zigbee group is made of, or can be given (`zha-device-endpoint-list`), as a
/// grouped list: the device's name, then its area, its endpoint and how many entities are on it.
/// A row is ticked to select it when the list is given a selection.
struct ZHADeviceEndpointList: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @EnvironmentObject private var context: DashboardContext
    let endpoints: [ZHADeviceEndpoint]
    let emptyText: String
    /// The ids of the rows that are ticked (``ZHADeviceEndpoint/id``); `nil` for a list that only
    /// shows.
    var selection: Binding<Set<String>>?

    private var strings: DashboardZHAStrings {
        integrationsStrings.zha
    }

    var body: some View {
        HAGroupedList {
            if endpoints.isEmpty {
                HAGroupedListNote(emptyText)
            }
            ForEach(endpoints) { endpoint in
                HAListItemButton(action: { toggle(endpoint.id) }) {
                    HAListItemText(headline: endpoint.device.displayName, supportingText: detail(endpoint))
                } start: {
                    if let selection {
                        let isSelected = selection.wrappedValue.contains(endpoint.id)
                        MaterialDesignIconsImage(
                            icon: isSelected ? .checkboxMarkedIcon : .checkboxBlankOutlineIcon,
                            size: 24
                        )
                        .foregroundStyle(isSelected ? Color.haPrimary : Color.secondary)
                    }
                } end: {
                    EmptyView()
                }
                .accessibilityAddTraits(selection?.wrappedValue.contains(endpoint.id) == true ? .isSelected : [])
            }
        }
    }

    private func toggle(_ id: String) {
        guard let selection else {
            return
        }
        if selection.wrappedValue.contains(id) {
            selection.wrappedValue.remove(id)
        } else {
            selection.wrappedValue.insert(id)
        }
    }

    /// The device registry says which area a device is in; the Zigbee list's own is used when the
    /// registry does not know the device.
    private func detail(_ endpoint: ZHADeviceEndpoint) -> String {
        let hass = context.hass
        let registered = endpoint.device.deviceRegistryId.flatMap { hass.devices[$0] }
        let area = registered.map { hass.area(hass.areaId(of: $0)) } ?? hass.area(endpoint.device.areaId)
        return [
            area?.name,
            "\(strings.groupsEndpoint) \(endpoint.endpointId)",
            strings.entitySummary(endpoint.entities.count),
        ].compactMap { $0 }.joined(separator: " · ")
    }
}

#Preview {
    ZHADeviceEndpointList(
        endpoints: ZHADeviceEndpoint.list(from: .array(
            DashboardZHAPreviewFixtures.endpoints(of: DashboardZHAPreviewFixtures.devices)
        )),
        emptyText: "No devices",
        selection: .constant(["\(DashboardZHAPreviewFixtures.bulbIEEE)_1"])
    )
    .padding()
    .environmentObject(DashboardIntegrationsPreviewFixtures.context)
}
