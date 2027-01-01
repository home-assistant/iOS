import Foundation
@testable import HADashboardPanelsKit
@testable import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The dialog of a card and the pages it opens, on the fixture dashboard.
enum DashboardCardDialogSnapshotPage: String, CaseIterable {
    /// A card with features and one of them custom, in the grid of a section.
    case tile
    case tilePad = "tile-pad"
    case tileAccessibilityText = "tile-accessibility-text"
    case entities
    case heading
    case button
    case stack
    case conditional
    /// A card with no visual editor.
    case custom
    /// A configuration the visual editor cannot show.
    case unsupported
    /// A new card written by hand.
    case manual
    case layout
    case visibility
    case visibilityEmpty = "visibility-empty"
    case condition
    case pickEntity = "pick-entity"
    case pickSuggestion = "pick-suggestion"
    case pickSuggestionPad = "pick-suggestion-pad"
    case pickCard = "pick-card"
    case badge
    case badgeAlert = "badge-alert"
    case badgeShortcut = "badge-shortcut"
    case pickBadge = "pick-badge"
    case pickBadgeSuggestion = "pick-badge-suggestion"

    @MainActor var size: CGSize {
        switch self {
        case .tilePad, .pickSuggestionPad: CGSize(width: 704, height: 900)
        case .tile, .entities, .conditional: CGSize(width: 402, height: 1400)
        // Ends above the calendar card, which shows the month it is drawn in.
        case .pickCard: CGSize(width: 402, height: 1200)
        case .tileAccessibilityText: CGSize(width: 402, height: 1800)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    func view() async -> AnyView {
        switch self {
        case .tile, .tilePad: await sheet(DashboardConfigPreviewCards.tile)
        case .tileAccessibilityText:
            await AnyView(sheet(DashboardConfigPreviewCards.tile).dynamicTypeSize(.accessibility3))
        case .entities: await sheet(DashboardConfigPreviewCards.entities)
        case .heading:
            await sheet([
                "type": "heading", "heading": "Living room", "icon": "mdi:sofa",
                "badges": [["type": "entity", "entity": "light.ceiling"], ["type": "entity"]],
            ])
        case .button: await sheet(["type": "button", "entity": "light.ceiling"])
        case .stack: await sheet(DashboardConfigPreviewCards.stack)
        case .conditional: await sheet(DashboardConfigPreviewCards.conditional)
        case .custom: await sheet(DashboardConfigPreviewCards.custom)
        case .unsupported: await sheet(["type": "tile", "entity": ["light.ceiling"]])
        case .manual: await sheet(["type": ""])
        case .layout:
            page(DashboardConfigLayoutEditor(
                value: .constant([
                    "type": "tile",
                    "entity": "light.ceiling",
                    "grid_options": ["columns": 6, "rows": 2],
                ]),
                grid: DashboardConfigGridPlace(sectionSpan: 1)
            ))
        case .visibility: page(DashboardConfigVisibilityEditor(value: .constant(DashboardConfigPreviewCards.tile)))
        case .visibilityEmpty:
            page(DashboardConfigVisibilityEditor(value: .constant(["type": "tile"])))
        case .condition:
            AnyView(
                NavigationStack {
                    DashboardConfigEditorPage(
                        kind: .condition,
                        value: .constant(["condition": "numeric_state", "entity": "light.ceiling", "above": 20]),
                        title: "Entity numeric state",
                        context: DashboardPanelsPreviewFixtures.context
                    )
                }
                .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
            )
        case .pickEntity: await sheet(nil)
        case .pickSuggestion, .pickSuggestionPad: picker { $0.entityId = "light.ceiling" }
        case .pickCard: picker { $0.tab = DashboardCardPickerTab.card.rawValue }
        case .badge:
            await sheet(["type": "entity", "entity": "light.ceiling", "show_name": true], kind: .badge)
        case .badgeAlert: await sheet(["type": "alert", "entity": "binary_sensor.front_door"], kind: .badge)
        case .badgeShortcut:
            await sheet([
                "type": "shortcut", "text": "Energy", "icon": "mdi:lightning-bolt",
                "tap_action": ["action": "navigate", "navigation_path": "/energy"],
            ], kind: .badge)
        case .pickBadge: picker(.badge) { $0.tab = DashboardCardPickerTab.card.rawValue }
        case .pickBadgeSuggestion: picker(.badge) { $0.entityId = "light.ceiling" }
        }
    }

    @MainActor
    private func sheet(_ value: HADashboardValue?, kind: DashboardItemKind = .card) async -> AnyView {
        let host = DashboardEditorDemoFixtures.host()
        let model = DashboardEditorDemoFixtures.model(host: host)
        await model.session.load()
        let list = kind == .badge ? "views/0/badges" : "views/0/sections/0/cards"
        return AnyView(
            DashboardItemEditorSheet(
                item: DashboardEditorItem(
                    kind: kind,
                    path: DashboardConfigPath(string: value == nil ? list : "\(list)/1"),
                    isNew: value == nil,
                    value: value
                ),
                model: model,
                services: DashboardConfigServices(host: host)
            )
            .environmentObject(model)
            .environmentObject(DashboardPanelsPreviewFixtures.context)
        )
    }

    @MainActor
    private func page(_ content: some View) -> AnyView {
        AnyView(
            NavigationStack {
                ScrollView {
                    content.padding()
                }
            }
            .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
        )
    }

    @MainActor
    private func picker(
        _ kind: DashboardConfigFormKind = .card,
        _ setUp: (DashboardCardPickerModel) -> Void
    ) -> AnyView {
        let model = DashboardCardPickerModel(
            context: DashboardPanelsPreviewFixtures.context,
            dashboard: .null,
            kind: kind
        )
        setUp(model)
        return AnyView(
            NavigationStack {
                DashboardConfigCardPicker(model: model) { _, _ in }
            }
            .dashboardConfigPreview([:])
        )
    }
}
