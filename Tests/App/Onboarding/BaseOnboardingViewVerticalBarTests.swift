@testable import HomeAssistant
import Shared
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
                .environment(\.onboardingAssumesVerticalBar, true)
        )

        #expect(items.map(\.title) == [Self.secondaryTitle, Self.primaryTitle])
        #expect(items.allSatisfy { $0.image != nil && $0.isEnabled })
    }

    @Test func barKeepsOnlyThePrimaryActionWithoutASecondaryOne() async throws {
        let items = try await trailingBarItems(
            view(hasSecondaryAction: false)
                .onboardingActionsInVerticalBar(primarySymbol: .checkmark)
                .disableOnboardingPrimaryAction(true)
                .environment(\.onboardingAssumesVerticalBar, true)
        )

        #expect(items.map(\.title) == [Self.primaryTitle])
        #expect(items.first?.isEnabled == false)
    }

    @Test func actionsStayAtTheBottomForScreensThatDoNotOptIn() async throws {
        let items = try await trailingBarItems(
            view(hasSecondaryAction: true)
                .environment(\.onboardingAssumesVerticalBar, true)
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

    private func trailingBarItems(_ view: some View) async throws -> [UIBarButtonItem] {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: NavigationStack { view })
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        for _ in 0 ..< 10 {
            try await Task.sleep(for: .milliseconds(50))
            window.layoutIfNeeded()
        }

        let navigationController = try #require(Self.navigationController(in: window.rootViewController))
        let item = try #require(navigationController.topViewController?.navigationItem)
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
