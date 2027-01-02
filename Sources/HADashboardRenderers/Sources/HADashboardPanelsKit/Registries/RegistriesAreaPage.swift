import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// An area's page (`ha-config-area-page`) with what changes it: the page as it is drawn
/// read-only, and in the bar the button that adds the area to something new and the one that opens
/// its editor (its picture, or the button that adds one, opens it too), which also deletes it after
/// asking; the page leaves once the area is gone.
public struct RegistriesAreaPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var isEditing = false
    @State private var isAddingTo = false
    @State private var version = 0
    private let areaId: String

    public init(host: Host, areaId: String) {
        self.host = host
        self.areaId = areaId
    }

    public var body: some View {
        DashboardAreaPage(host: host, areaId: areaId, onEdit: { isEditing = true })
            .id(version)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAddingTo = true
                    } label: {
                        Label(strings.devices.addTo, systemSymbol: .plus)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isEditing = true
                    } label: {
                        Label(strings.areaEdit, systemSymbol: .pencil)
                    }
                }
            }
            .sheet(isPresented: $isAddingTo) {
                NavigationStack {
                    RegistriesAreaAddToPage(host: host, areaId: areaId)
                }
                .modifier(host.surroundings())
            }
            .sheet(isPresented: $isEditing) {
                RegistriesAreaEditorSheet(
                    host: host,
                    areaId: areaId,
                    onDone: { version += 1 },
                    onDeleted: { dismiss() }
                )
            }
    }
}

#Preview {
    NavigationStack {
        RegistriesAreaPage(host: DashboardRegistriesPreviewHost(), areaId: "living_room")
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
