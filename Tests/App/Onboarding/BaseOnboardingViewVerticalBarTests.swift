@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

@Suite(.sharedState)
@MainActor
struct BaseOnboardingViewVerticalBarTests {
    private static let primaryTitle = "Next"
    private static let secondaryTitle = "Learn more"

    @Test func actionsMoveIntoTheBarWhenItRunsVertically() async throws {
        let items = try await trailingBarItems(
            view(hasSecondaryAction: true)
                .onboardingActionsInVerticalBar()
                .environment(\.onboardingAssumesVerticalBar, true),
            until: { $0.count == 2 }
        )

        #expect(items.map(\.title) == [Self.secondaryTitle, Self.primaryTitle])
        #expect(items.allSatisfy { $0.image != nil && $0.isEnabled })
    }

    @Test func barKeepsOnlyThePrimaryActionWithoutASecondaryOne() async throws {
        let items = try await trailingBarItems(
            view(hasSecondaryAction: false)
                .onboardingActionsInVerticalBar(primarySymbol: .checkmark)
                .disableOnboardingPrimaryAction(true)
                .environment(\.onboardingAssumesVerticalBar, true),
            until: { $0.count == 1 }
        )

        #expect(items.map(\.title) == [Self.primaryTitle])
        #expect(items.first?.isEnabled == false)
    }

    @Test func actionsStayAtTheBottomForScreensThatDoNotOptIn() async throws {
        let items = try await trailingBarItems(
            view(hasSecondaryAction: true)
                .environment(\.onboardingAssumesVerticalBar, true),
            until: { _ in false }
        )

        #expect(items.isEmpty)
    }

    private func view(hasSecondaryAction: Bool) -> some View {
        BaseOnboardingView(
            illustration: { Image(.Onboarding.lock) },
            title: "What is your home network?",
            primaryDescription: "For the best experience, Home Assistant needs to know your home network.",
            primaryActionTitle: Self.primaryTitle,
            primaryAction: {},
            secondaryActionTitle: hasSecondaryAction ? Self.secondaryTitle : nil,
            secondaryAction: hasSecondaryAction ? {} : nil
        )
    }

    private func trailingBarItems(
        _ view: some View,
        until isSettled: ([UIBarButtonItem]) -> Bool
    ) async throws -> [UIBarButtonItem] {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: NavigationStack { view })
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        var items: [UIBarButtonItem] = []
        let deadline = ContinuousClock.now.advanced(by: .seconds(5))
        repeat {
            try await Task.sleep(for: .milliseconds(50))
            window.layoutIfNeeded()
            items = Self.trailingBarItems(in: window)
        } while !isSettled(items) && ContinuousClock.now < deadline
        return items
    }

    private static func trailingBarItems(in window: UIWindow) -> [UIBarButtonItem] {
        guard let item = navigationController(in: window.rootViewController)?.topViewController?.navigationItem else {
            return []
        }
        return item.trailingItemGroups.flatMap(\.barButtonItems) + (item.rightBarButtonItems ?? [])
    }

    private static func navigationController(in controller: UIViewController?) -> UINavigationController? {
        guard let controller else { return nil }
        if let navigationController = controller as? UINavigationController {
            return navigationController
        }
        return controller.children.lazy.compactMap { navigationController(in: $0) }.first
    }
}
