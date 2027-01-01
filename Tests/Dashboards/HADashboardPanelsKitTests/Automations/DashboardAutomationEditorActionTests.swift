@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing
import UIKit

// swiftformat:disable hoistAwait hoistTry

/// A row that leads to an editor asks the host for it when the host shows editors itself, and
/// pushes it otherwise. A row that leads to any other page always pushes.
@MainActor
struct DashboardAutomationEditorActionTests {
    private final class Opened {
        var routes: [AutomationsRoute] = []
    }

    /// Shows the row that leads to an address, taps it, and says how many screens there are then.
    private func screensAfterTapping(_ path: String, openEditor: DashboardAutomationEditorAction?) async throws -> Int {
        let page = NavigationStack {
            List {
                DashboardConfigNavigationRow(path: path, title: "Row", onUnavailable: {})
            }
        }
        .environment(\.dashboardConfigDestination, DashboardConfigDestination { _ in AnyView(Text(verbatim: "Page")) })
        .environment(\.dashboardAutomationEditor, openEditor)
        let host = UIHostingController(rootView: page)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = host
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        await settle(window) { !views(of: UICollectionView.self, in: window).isEmpty }
        let list = try #require(views(of: UICollectionView.self, in: window).first)
        await settle(window) { list.numberOfSections > 0 && list.numberOfItems(inSection: 0) > 0 }
        let row = IndexPath(item: 0, section: 0)
        list.selectItem(at: row, animated: false, scrollPosition: [])
        list.delegate?.collectionView?(list, didSelectItemAt: row)
        if list.delegate?.collectionView?(list, canPerformPrimaryActionForItemAt: row) == true {
            list.delegate?.collectionView?(list, performPrimaryActionForItemAt: row)
        }
        let navigation = try #require(controllers(of: UINavigationController.self, in: host).first)
        await settle(window) { navigation.viewControllers.count > 1 }
        return navigation.viewControllers.count
    }

    private func views<T: UIView>(of type: T.Type, in view: UIView) -> [T] {
        (view as? T).map { [$0] } ?? view.subviews.flatMap { views(of: type, in: $0) }
    }

    private func controllers<T: UIViewController>(of type: T.Type, in controller: UIViewController) -> [T] {
        (controller as? T).map { [$0] } ?? controller.children.flatMap { controllers(of: type, in: $0) }
    }

    /// Lays the window out until what is asked for holds, for two seconds at most.
    private func settle(_ window: UIWindow, until isDone: () -> Bool) async {
        let deadline = Date().addingTimeInterval(2)
        repeat {
            try? await Task.sleep(for: .milliseconds(50))
            window.layoutIfNeeded()
        } while !isDone() && Date() < deadline
    }

    @Test func theHostIsAskedForAnEditor() async throws {
        let opened = Opened()
        let screens = try await screensAfterTapping(
            "/config/automation/edit/1700000000001",
            openEditor: DashboardAutomationEditorAction { route, _ in opened.routes.append(route) }
        )
        #expect(opened.routes == [.automationEditor(id: "1700000000001")])
        #expect(screens == 1)
    }

    @Test func anEditorIsPushedWhenTheHostDoesNotShowIt() async throws {
        #expect(try await screensAfterTapping("/config/automation/edit/1700000000001", openEditor: nil) == 2)
    }

    @Test func tracesArePushed() async throws {
        let opened = Opened()
        let screens = try await screensAfterTapping(
            "/config/automation/trace/1700000000001",
            openEditor: DashboardAutomationEditorAction { route, _ in opened.routes.append(route) }
        )
        #expect(opened.routes.isEmpty)
        #expect(screens == 2)
    }

    @Test(arguments: [
        (AutomationsItemDomain.automation, AutomationsRoute.automationEditor(id: nil)),
        (.script, .scriptEditor(id: nil)),
    ])
    func aBlueprintStartsANewOne(domain: AutomationsItemDomain, route: AutomationsRoute) {
        let blueprint = Blueprint(path: "homeassistant/motion_light.yaml", domain: domain, name: "Motion light")
        #expect(blueprint.newItemRoute == route)
        #expect(blueprint.newItemConfig == ["use_blueprint": ["path": "homeassistant/motion_light.yaml"]])
    }
}
