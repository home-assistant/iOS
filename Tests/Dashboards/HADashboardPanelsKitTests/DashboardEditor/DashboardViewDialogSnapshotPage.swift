import Foundation
@testable import HADashboardPanelsKit
@testable import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The dialogs of sections and views, and the configuration of the whole dashboard, on the fixture
/// dashboard.
enum DashboardViewDialogSnapshotPage: String, CaseIterable {
    case createSection = "create-section"
    case pickStrategy = "pick-strategy"
    case section
    case sectionPad = "section-pad"
    /// A section that fills itself.
    case automaticSection = "automatic-section"
    case automaticEntities = "automatic-entities"
    case automaticControls = "automatic-controls"
    case newView = "new-view"
    case editView = "edit-view"
    case editViewPad = "edit-view-pad"
    case editViewAccessibilityText = "edit-view-accessibility-text"
    /// A view of cards that is to be one of sections.
    case convertView = "convert-view"
    case background
    case users
    case header
    case footer
    case moveSection = "move-section"
    case moveView = "move-view"
    case raw
    case rawPad = "raw-pad"

    @MainActor var size: CGSize {
        switch self {
        case .sectionPad, .editViewPad, .rawPad: CGSize(width: 704, height: 900)
        case .editView, .pickStrategy, .automaticSection: CGSize(width: 402, height: 1200)
        case .editViewAccessibilityText: CGSize(width: 402, height: 1800)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    func view() async -> AnyView {
        switch self {
        case .createSection:
            await sheet { _, services in
                DashboardCreateSectionSheet(viewIndex: 0, services: services)
            }
        case .pickStrategy:
            await sheet { _, _ in
                NavigationStack {
                    DashboardSectionStrategyPicker { _ in }
                }
            }
        case .section, .sectionPad:
            await section([
                "type": "grid", "title": "Kitchen", "column_span": 2, "background": ["color": "teal", "opacity": 40],
                "cards": [["type": "tile", "entity": "light.ceiling"]],
            ])
        case .automaticSection: await section(["strategy": ["type": "device"]])
        case .automaticEntities:
            await section(["strategy": ["type": "entities", "title": "Lights", "entity_types": ["light"]]])
        case .automaticControls: await section(["strategy": ["type": "common-controls", "limit": 4]])
        case .newView: await view(nil)
        case .editView, .editViewPad: await view(0)
        case .editViewAccessibilityText: await AnyView(view(0).dynamicTypeSize(.accessibility3))
        case .convertView: await view(1) { $0["type"] = "sections" }
        case .background:
            page(DashboardConfigBackgroundPreview(view: [
                "type": "sections", "background": "#44739e",
            ]))
        case .users:
            page(DashboardConfigViewVisibilityEditor(value: .constant(["title": "One", "visible": []])))
        case .header: await part(.header)
        case .footer: await part(.footer)
        case .moveSection: await move("views/0/sections/0")
        case .moveView: await move("views/1")
        case .raw, .rawPad:
            await sheet { model, _ in
                DashboardRawEditorSheet(model: model)
            }
        }
    }

    /// A sheet of the editor, over a dashboard that was read.
    @MainActor
    private func sheet(
        configuration: HADashboardValue = DashboardEditorDemoFixtures.configuration,
        @ViewBuilder _ content: (DashboardEditorModel, DashboardConfigServices) -> some View
    ) async -> AnyView {
        let host = DashboardEditorDemoFixtures.host(configuration: configuration)
        let model = DashboardEditorDemoFixtures.model(host: host)
        await model.session.load()
        return AnyView(
            content(model, DashboardConfigServices(host: host))
                .environmentObject(model)
                .environmentObject(DashboardPanelsPreviewFixtures.context)
        )
    }

    @MainActor
    private func section(_ value: HADashboardValue) async -> AnyView {
        await sheet { model, services in
            DashboardSectionEditorSheet(
                item: DashboardEditorItem(
                    kind: .section,
                    path: DashboardConfigPath(string: "views/0/sections/1"),
                    isNew: false,
                    value: value
                ),
                model: model,
                services: services
            )
        }
    }

    /// The dialog of a view, which was changed since it was read.
    @MainActor
    private func view(
        _ index: Int?,
        _ change: (inout [String: HADashboardValue]) -> Void = { _ in }
    ) async -> AnyView {
        await sheet { model, services in
            DashboardViewEditorSheet(index: index, model: model, services: services, change: change)
        }
    }

    @MainActor
    private func part(_ part: DashboardViewPart) async -> AnyView {
        await sheet { model, services in
            DashboardViewPartSheet(part: part, viewIndex: 0, model: model, services: services)
        }
    }

    @MainActor
    private func move(_ path: String) async -> AnyView {
        await sheet { _, _ in
            DashboardEditorViewPickerSheet(
                host: DashboardEditorDemoFixtures.host(),
                urlPath: DashboardEditorDemoFixtures.urlPath,
                path: DashboardConfigPath(string: path)
            )
        }
    }

    @MainActor
    private func page(_ content: some View) -> AnyView {
        AnyView(
            NavigationStack {
                ScrollView {
                    content.padding()
                }
            }
            .dashboardConfigPreview([:])
        )
    }
}
