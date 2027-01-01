import Foundation
@testable import HADashboardPanelsKit
import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The dashboard editor in the states the snapshot tests draw it, on the fixture dashboard.
enum DashboardEditorSnapshotPage: String, CaseIterable {
    case sections
    case sectionsPad = "sections-pad"
    /// The largest text that is not one of the accessibility sizes.
    case sectionsLargeText = "sections-large-text"
    case sectionsAccessibilityText = "sections-accessibility-text"
    case masonry
    case masonryPad = "masonry-pad"
    case sidebarPad = "sidebar-pad"
    case panel
    case strategyView = "strategy-view"
    /// A dashboard with no views yet.
    case empty
    /// A dashboard a strategy makes: taking control is asked for first.
    case takeControl = "take-control"
    /// One whose strategy is not known here, which can only be started empty.
    case takeControlEmpty = "take-control-empty"
    case yaml
    case unreadable
    case saveFailed = "save-failed"
    case changedElsewhere = "changed-elsewhere"
    case moveCard = "move-card"

    @MainActor var size: CGSize {
        switch self {
        case .sectionsPad, .masonryPad, .sidebarPad: CGSize(width: 1024, height: 1000)
        case .sections: CGSize(width: 402, height: 1300)
        case .sectionsLargeText, .sectionsAccessibilityText: CGSize(width: 402, height: 1500)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    func view() async -> AnyView {
        switch self {
        case .sections, .sectionsPad: AnyView(screen())
        case .sectionsLargeText: AnyView(screen().dynamicTypeSize(.xxxLarge))
        case .sectionsAccessibilityText: AnyView(screen().dynamicTypeSize(.accessibility3))
        case .masonry, .masonryPad: AnyView(screen(viewIndex: 1))
        case .sidebarPad: AnyView(screen(viewIndex: 2))
        case .panel: AnyView(screen(viewIndex: 3))
        case .strategyView: AnyView(screen(viewIndex: 4))
        case .empty: AnyView(screen(DashboardEditorDemoFixtures.host(configuration: ["views": []])))
        case .takeControl:
            AnyView(screen(DashboardEditorDemoFixtures.host(configuration: ["strategy": ["type": "home"]])))
        case .takeControlEmpty:
            AnyView(screen(DashboardEditorDemoFixtures.host(
                configuration: ["strategy": ["type": "custom:mine"]]
            )))
        case .yaml: AnyView(screen(Self.yamlHost()))
        case .unreadable: AnyView(screen(Self.refusingHost()))
        case .saveFailed: AnyView(banner(.failed("Unauthorized")))
        case .changedElsewhere: AnyView(banner(.changedElsewhere))
        case .moveCard:
            await sheet(DashboardEditorViewPickerSheet(
                host: DashboardEditorDemoFixtures.host(),
                urlPath: DashboardEditorDemoFixtures.urlPath,
                path: DashboardConfigPath(string: "views/0/sections/0/cards/1")
            ))
        }
    }

    @MainActor
    private func screen(
        _ host: DashboardPanelsPreviewHost? = nil,
        viewIndex: Int = 0
    ) -> some View {
        DashboardEditorScreen(
            host: host ?? DashboardEditorDemoFixtures.host(),
            urlPath: DashboardEditorDemoFixtures.urlPath,
            viewIndex: viewIndex,
            clipboard: DashboardClipboard()
        )
    }

    /// A sheet of the editor, over a dashboard that was read.
    @MainActor
    private func sheet(_ sheet: some View) async -> AnyView {
        let model = DashboardEditorDemoFixtures.model()
        await model.session.load()
        return AnyView(
            sheet
                .environmentObject(model)
                .environmentObject(DashboardPanelsPreviewFixtures.context)
        )
    }

    @MainActor
    private func banner(_ state: DashboardEditSaveState) -> some View {
        DashboardEditorSaveBanner(state: state)
            .padding()
            .frame(maxHeight: .infinity, alignment: .top)
            .environmentObject(DashboardEditorDemoFixtures.model())
    }

    @MainActor
    private static func yamlHost() -> DashboardPanelsPreviewHost {
        let host = DashboardEditorDemoFixtures.host()
        host.dashboardsServer.panels = [
            DashboardEditorDemoFixtures.urlPath: ["config": ["mode": "yaml"]],
        ]
        return host
    }

    @MainActor
    private static func refusingHost() -> DashboardPanelsPreviewHost {
        let host = DashboardEditorDemoFixtures.host()
        host.dashboardsServer.refusal = DashboardPanelError(message: "The server is on fire")
        return host
    }
}
