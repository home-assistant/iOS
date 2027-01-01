@testable import HADashboardUIKit
import SwiftUI
import Testing

/// A row of an entity's details that leads to a page of the server's settings shows the page over
/// the details when the host draws it, and asks the host to navigate otherwise.
@MainActor
struct DashboardMoreInfoPageLinkTests {
    private static let devicePath = "/config/devices/device/abc"

    private final class Recorder {
        var pushed: [DashboardMoreInfoDestination] = []
        var navigated: [String] = []
    }

    private func link(
        draws: Bool,
        hasStack: Bool,
        recorder: Recorder
    ) -> DashboardMoreInfoPageLink {
        let context = DashboardContext()
        context.perform = { request in
            if case let .navigate(path, _) = request {
                recorder.navigated.append(path)
            }
        }
        return DashboardMoreInfoPageLink(
            entityId: "light.ceiling",
            context: context,
            destination: draws ? DashboardConfigDestination { _ in AnyView(EmptyView()) } : .none,
            push: hasStack ? { recorder.pushed.append($0) } : nil
        )
    }

    @Test func aPageTheHostDrawsIsPushedOntoTheDetails() {
        let recorder = Recorder()
        link(draws: true, hasStack: true, recorder: recorder).open(Self.devicePath)
        #expect(recorder.pushed == [
            DashboardMoreInfoDestination(entityId: "light.ceiling", route: nil, address: Self.devicePath),
        ])
        #expect(recorder.navigated.isEmpty)
    }

    @Test func aPageTheHostDoesNotDrawIsAskedOfTheHost() {
        let recorder = Recorder()
        link(draws: false, hasStack: true, recorder: recorder).open(Self.devicePath)
        #expect(recorder.pushed.isEmpty)
        #expect(recorder.navigated == [Self.devicePath])
    }

    @Test func outsideADetailsStackThePageIsAskedOfTheHost() {
        let recorder = Recorder()
        link(draws: true, hasStack: false, recorder: recorder).open(Self.devicePath)
        #expect(recorder.pushed.isEmpty)
        #expect(recorder.navigated == [Self.devicePath])
    }

    @Test func aPageIsToldApartFromTheDetailsOfItsEntity() {
        let details = DashboardMoreInfoDestination(entityId: "light.ceiling", route: nil)
        let page = DashboardMoreInfoDestination(entityId: "light.ceiling", route: nil, address: Self.devicePath)
        #expect(details.address == nil)
        #expect(details != page)
    }
}
