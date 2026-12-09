@testable import HomeAssistant
@testable import Shared
import Testing

@MainActor
struct ContainerViewModelTests {
    @Test func assistSettingsArePresentedAsASheet() {
        let sut = ContainerViewModel()

        sut.presentAssistSettings()

        guard case .assistSettings = sut.presentedSheet else {
            Issue.record("expected the Assist settings sheet, got \(String(describing: sut.presentedSheet))")
            return
        }
        #expect(sut.presentedSheet?.id == "assistSettings")
    }

    @Test func theDownloadManagerIsPresentedWithItsViewModel() {
        let sut = ContainerViewModel()
        let downloads = DownloadManagerViewModel()

        sut.presentDownloadManager(downloads)

        guard case let .downloadManager(presented) = sut.presentedSheet else {
            Issue.record("expected the download manager sheet, got \(String(describing: sut.presentedSheet))")
            return
        }
        #expect(presented === downloads)
        #expect(sut.presentedSheet?.id == "downloadManager")
    }

    @Test func onboardingPermissionsCoverTheScreen() {
        let sut = ContainerViewModel()
        let server = Server.fake()

        sut.presentOnboardingPermissions(server: server, steps: [])

        guard case let .onboardingPermissions(presentedServer, steps) = sut.fullScreenCover else {
            Issue.record("expected the onboarding permissions cover")
            return
        }
        #expect(presentedServer.identifier == server.identifier)
        #expect(steps.isEmpty)
        #expect(sut.fullScreenCover?.id == "onboardingPermissions")
    }
}
