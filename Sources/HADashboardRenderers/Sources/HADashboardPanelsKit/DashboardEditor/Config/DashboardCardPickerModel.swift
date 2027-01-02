import Combine
import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Where the picker of a card or a badge is: what is searched, which parts of the home are open and
/// which entity cards are suggested for.
@MainActor
final class DashboardCardPickerModel: ObservableObject {
    @Published var tab: String? = DashboardCardPickerTab.entity.rawValue
    @Published var entitySearch = ""
    @Published var cardSearch = ""
    @Published var entityId: String?
    @Published private(set) var expanded: Set<String>

    /// Whether cards or badges are picked.
    let kind: DashboardConfigFormKind
    let tree: DashboardEntityTree
    let catalog: DashboardCardCatalog
    let badges: DashboardBadgeCatalog
    private let context: DashboardContext
    private let stubs: DashboardCardStubs
    /// What a new card of each kind starts as, looked for once.
    private var made: [DashboardCardType: HADashboardValue] = [:]
    private var madeBadges: [String: HADashboardValue] = [:]

    init(context: DashboardContext, dashboard: HADashboardValue, kind: DashboardConfigFormKind = .card) {
        let tree = DashboardEntityTree(context: context)
        self.context = context
        self.kind = kind
        self.tree = tree
        self.catalog = DashboardCardCatalog(words: context.strings.form.words)
        self.badges = DashboardBadgeCatalog(words: context.strings.form.words)
        self.stubs = DashboardCardStubs(context: context, dashboard: dashboard)
        self.expanded = tree.initiallyExpanded
    }

    var shownTab: DashboardCardPickerTab {
        tab.flatMap(DashboardCardPickerTab.init) ?? .entity
    }

    /// The search of the tab that is open; there is one field for both.
    var search: String {
        get { shownTab == .entity ? entitySearch : cardSearch }
        set {
            if shownTab == .entity {
                entitySearch = newValue
            } else {
                cardSearch = newValue
            }
        }
    }

    func isExpanded(_ id: String) -> Bool {
        expanded.contains(id)
    }

    func toggle(_ id: String) {
        expanded.formSymmetricDifference([id])
    }

    func stub(_ type: DashboardCardType) -> HADashboardValue {
        if let stub = made[type] {
            return stub
        }
        let stub = HADashboardValue.object(stubs.card(type))
        made[type] = stub
        return stub
    }

    func badgeStub(_ type: String) -> HADashboardValue {
        if let stub = madeBadges[type] {
            return stub
        }
        let stub = HADashboardValue.object(stubs.badge(type))
        madeBadges[type] = stub
        return stub
    }

    var suggestions: [DashboardCardSuggestion] {
        guard let entityId else {
            return []
        }
        return kind == .badge
            ? DashboardBadgeSuggestions(context: context).badges(for: entityId)
            : DashboardCardSuggestions(context: context).cards(for: entityId)
    }

    /// The picker's words, which it has twice: about cards, and about badges.
    func words(card: String, badge: String) -> String {
        context.strings.form.words.text(kind == .badge ? badge : card)
    }

    /// The tree as rows: a branch's own only while it is open.
    func rows(_ nodes: [DashboardEntityTree.Node], depth: Int = 0) -> [DashboardCardPickerRow] {
        nodes.flatMap { node in
            [DashboardCardPickerRow(node: node, depth: depth)]
                + (expanded.contains(node.id) ? rows(node.children, depth: depth + 1) : [])
        }
    }
}
