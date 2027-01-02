import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each page and editor of the registries the snapshot tests draw, on the fixture host, once it
/// has read what it shows: the lists in a stack as the app pushes them, the editors in a stack as
/// a sheet shows them.
enum RegistriesSnapshotPage: String, CaseIterable {
    case areas
    case area
    case areaAddTo
    case areaEditor
    case newFloor
    case labels
    case labelEditor
    case newLabel
    case labelEditorFailed
    case categories
    case categoryEditor
    case tags
    case tagEditor
    case newTag
    case people
    case personEditor
    case zones
    case zoneEditor
    case newZone
    case homeZoneEditor
    case users
    case addUser
    case userDetails
    case systemUserDetails

    /// Taller than a phone for the long forms, so the whole of them is drawn.
    var size: CGSize {
        switch self {
        case .areaEditor: CGSize(width: 402, height: 1500)
        case .zoneEditor, .newZone, .tagEditor, .addUser, .userDetails: CGSize(width: 402, height: 1100)
        default: PanelSnapshotRenderer.phone
        }
    }

    // One switch from a page's name to its view.
    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardRegistriesPreviewHost()
        NavigationStack {
            switch self {
            case .areas:
                RegistriesAreasPage(host: host)
            case .area:
                RegistriesAreaPage(host: host, areaId: "living_room")
            case .areaAddTo:
                RegistriesAreaAddToPage(host: host, areaId: "living_room")
            case .areaEditor:
                RegistriesAreaEditorPage(host: host, areaId: "living_room")
            case .newFloor:
                RegistriesFloorEditorPage(host: host, floorId: nil)
            case .labels:
                RegistriesLabelsPage(host: host)
            case .labelEditor:
                RegistriesLabelEditorPage(host: host, label: Self.label)
            case .newLabel:
                RegistriesLabelEditorPage(host: host, label: nil)
            case .labelEditorFailed:
                RegistriesFormPage(
                    host: host,
                    title: "New label",
                    fields: RegistriesLabelEditor.fields,
                    data: ["name": "Lighting"],
                    labels: RegistriesLabelEditor.labels(RegistriesStrings()),
                    saveTitle: "Create",
                    isNew: true,
                    save: { _ in nil },
                    failure: "The name Lighting (lighting) is already in use",
                    header: { _ in EmptyView() },
                    footer: { _ in EmptyView() }
                )
            case .categories:
                RegistriesCategoriesPage(host: host, scope: .automation)
            case .categoryEditor:
                RegistriesCategoryEditorPage(
                    host: host,
                    scope: .automation,
                    category: ConfigCategory(categoryId: "lights", name: "Lights", icon: "mdi:lightbulb")
                )
            case .tags:
                RegistriesTagsPage(host: host)
            case .tagEditor:
                RegistriesTagEditorPage(host: host, tag: ConfigTag(id: "8f1b2c3d-front-door", name: "Front door"))
            case .newTag:
                RegistriesTagEditorPage(host: host, tag: nil)
            case .people:
                RegistriesPeoplePage(host: host)
            case .personEditor:
                RegistriesPersonEditorPage(
                    host: host,
                    person: ConfigPerson(id: "anne", name: "Anne", deviceTrackers: ["device_tracker.anne_phone"])
                )
            case .zones:
                RegistriesZonesPage(host: host)
            case .zoneEditor:
                RegistriesZoneEditorPage(host: host, target: .zone(Self.zone), home: (52.37, 4.89))
            case .newZone:
                RegistriesZoneEditorPage(host: host, target: .new, home: (52.37, 4.89))
            case .homeZoneEditor:
                RegistriesZoneEditorPage(
                    host: host,
                    target: .home(name: "Home", data: ["latitude": 52.37, "longitude": 4.89, "radius": 100]),
                    home: (52.37, 4.89)
                )
            case .users:
                RegistriesUsersPage(host: host)
            case .addUser:
                RegistriesFormPage(
                    host: host,
                    title: "Add user",
                    fields: RegistriesUserEditor.addFields,
                    data: ["local_only": false, "admin": false],
                    labels: RegistriesUserEditor.labels(RegistriesStrings()),
                    helpers: RegistriesUserEditor.helpers(RegistriesStrings()),
                    saveTitle: "Create",
                    isNew: true,
                    save: { _ in nil }
                )
            case .userDetails:
                RegistriesUserDetailPage(
                    host: host,
                    user: ConfigUser(
                        id: "b1f6a7c2",
                        name: "Anne",
                        username: "anne",
                        isLocalOnly: true,
                        groups: [.users]
                    ),
                    viewerIsOwner: true,
                    onChangeCredentials: { _ in },
                    onDone: {}
                )
            case .systemUserDetails:
                RegistriesUserDetailPage(
                    host: host,
                    user: ConfigUser(id: "0a9d", name: "Supervisor", isSystemGenerated: true, groups: [.admin]),
                    viewerIsOwner: true,
                    onChangeCredentials: { _ in },
                    onDone: {}
                )
            }
        }
        .environmentObject(host.context)
        // The map's tiles come from Apple's servers after the page is drawn.
        .environment(\.registriesShowsZoneMap, false)
    }

    private static let label = ConfigLabel(
        labelId: "lighting",
        name: "Lighting",
        icon: "mdi:lightbulb-group",
        color: "amber",
        description: "Everything that shines"
    )

    private static let zone = ConfigZone(
        id: "office",
        name: "Office",
        icon: "mdi:briefcase",
        latitude: 52.3702,
        longitude: 4.8952,
        radius: 150
    )
}
