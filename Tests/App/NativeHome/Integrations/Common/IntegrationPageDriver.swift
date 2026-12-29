#if os(iOS)
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import SwiftUI
import UIKit

/// Uses a page of the integrations' panels on the fixture host as a person would: reads what it says,
/// taps its rows and answers its alerts.
@MainActor
struct IntegrationPageDriver {
    let host: DashboardPanelsPreviewHost
    let screen: SwiftUIScreenDriver

    init(
        host: DashboardPanelsPreviewHost? = nil,
        @ViewBuilder page: (DashboardPanelsPreviewHost) -> some View
    ) {
        let host = host ?? DashboardIntegrationsPreviewFixtures.host()
        self.host = host
        self.screen = SwiftUIScreenDriver(
            page(host)
                .integrationsDestination(host: host)
                .environmentObject(host.context)
        )
        // SwiftUI does not keep a window without a scene up to date.
        screen.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        screen.window.layer.speed = 100
    }

    var requests: [IntegrationsServerRequest] {
        host.integrationsServer.requests
    }

    /// Whether the page comes to say something.
    func says(_ text: String) async -> Bool {
        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline {
            if await screen.accessibilityLabels().contains(where: { $0.contains(text) }) {
                return true
            }
        }
        return false
    }

    /// Taps the element whose label begins with a text, once it is there.
    func tap(_ text: String) async -> Bool {
        guard await says(text) else {
            return false
        }
        let labels = await screen.accessibilityLabels()
        guard let label = labels.first(where: { $0 == text }) ?? labels.first(where: { $0.hasPrefix(text) }) else {
            return false
        }
        // A heading can say the same as the button under it.
        var isTapped = false
        for occurrence in labels.indices where labels[occurrence] == label {
            isTapped = await screen.tapButton(
                titled: label,
                occurrence: labels[..<occurrence].filter { $0 == label }.count
            ) || isTapped
        }
        return isTapped
    }

    /// Picks an item of one of the page's menus, those in its bar included.
    func choose(_ title: String) async -> Bool {
        let bar = screen.barButtons.compactMap(\.menu)
        let buttons = screen.views(of: UIButton.self, in: screen.window).filter { $0.menu != nil }
        buttons.forEach { $0.sendActions(for: .menuActionTriggered) }
        await screen.settle(1)
        guard let action = (bar + buttons.compactMap(\.menu)).flatMap(Self.actions).first(where: { $0.title == title }) else {
            return false
        }
        action.perform(NSSelectorFromString("performWithSender:target:"), with: screen.window, with: nil)
        await screen.settle()
        return true
    }

    private static func actions(in menu: UIMenu) -> [UIAction] {
        menu.children.flatMap { element -> [UIAction] in
            switch element {
            case let action as UIAction: [action]
            case let menu as UIMenu: actions(in: menu)
            default: []
            }
        }
    }

    /// Whether an alert with a title comes up.
    func asks(_ title: String) async -> Bool {
        await screen.waitUntil(timeout: 20) { screen.alert?.title == title }
    }

    /// Writes in the alert's field and taps one of its buttons.
    func answer(_ text: String? = nil, with button: String) async {
        if let text, let field = screen.alert?.textFields?.first {
            field.text = text
            field.sendActions(for: .editingChanged)
            await screen.settle()
        }
        await screen.tapAlertButton(button)
    }

    /// Whether the server comes to be asked something.
    func isAsked(_ request: IntegrationsServerRequest) async -> Bool {
        await screen.waitUntil(timeout: 20) { requests.contains(request) }
    }
}
#endif
