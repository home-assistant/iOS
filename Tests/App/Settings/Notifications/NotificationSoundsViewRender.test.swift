@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Shared state: playing and importing touch the app container's `Library/Sounds` folder.
@Suite(.sharedState)
@MainActor
struct NotificationSoundsViewRenderTests {
    private func makeDriver() async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            NotificationSoundsView()
                .environmentObject(ViewControllerProvider())
        )
    }

    @Test func rendersEachCategory() async {
        let driver = await makeDriver()
        defer { driver.close() }
        // The segmented picker, then the imported sounds followed by the two import buttons.
        #expect(driver.sectionCount == 2)
        #expect(driver.rowCount(inSection: 1) >= 2)

        // Bundled: one row per sound shipped with the app, and no import buttons.
        await driver.selectSegment(1)
        await #expect(driver.waitUntil { driver.rowCount(inSection: 1) > 50 })
        // Tapping a bundled sound plays it.
        await driver.tapRow(IndexPath(item: 0, section: 1))

        // System: the imported system sounds followed by the import button.
        await driver.selectSegment(2)
        await #expect(driver.waitUntil { driver.rowCount(inSection: 1) < 50 })
    }

    @Test func importingFromFileSharingShowsTheResult() async throws {
        try await LibrarySoundsFolder.preserved {
            let driver = await makeDriver()
            defer { driver.close() }

            // "Import from file sharing" is the last row of the imported section.
            await driver.tapRow(IndexPath(item: driver.rowCount(inSection: 1) - 1, section: 1))
            // The import finishes with an alert reporting how many sounds were copied.
            await #expect(driver.waitUntil(timeout: 30) { driver.alert != nil })
            await driver.tapAlertButton()
        }
    }

    /// The imported system sounds are undone by restoring the sounds folder as it was.
    @Test func importingSystemSoundsShowsTheResultAndCleansUp() async throws {
        try await LibrarySoundsFolder.preserved {
            let driver = await makeDriver()
            defer { driver.close() }

            await driver.selectSegment(2)
            await #expect(driver.waitUntil { driver.rowCount(inSection: 1) < 50 })
            // "Import system sounds" is the last row of the system section.
            await driver.tapRow(IndexPath(item: driver.rowCount(inSection: 1) - 1, section: 1))
            await #expect(driver.waitUntil(timeout: 30) { driver.alert != nil })
            await driver.tapAlertButton()
        }
    }

    /// On the Mac the screen explains where to drop sounds instead of offering the importers, and
    /// lists no imported sounds.
    @Test func rendersTheMacLayout() async {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        let driver = await makeDriver()
        defer { driver.close() }
        #expect(driver.sectionCount == 2)
        // The instructions and the "open folder" button, with no imported sounds above them.
        #expect(driver.rowCount(inSection: 1) == 2)
    }

    /// A sound file that cannot be played reports the error instead of playing.
    @Test func aBrokenSoundReportsTheError() async throws {
        let folder = try NotificationSoundsViewModel().librarySoundsURL()
        let broken = folder.appendingPathComponent("zzzz-b2-broken-\(UUID().uuidString).wav")
        try Data("not a sound".utf8).write(to: broken)
        defer { try? FileManager.default.removeItem(at: broken) }

        let driver = await makeDriver()
        defer { driver.close() }

        // Imported sounds are sorted by name, so the broken one comes right before the two import buttons.
        let row = driver.rowCount(inSection: 1) - 3
        try #require(row >= 0)
        await driver.tapRow(IndexPath(item: row, section: 1))

        // The playback error is shown in an error alert.
        await #expect(driver.waitUntil { driver.alert != nil })
        #expect(driver.alert?.title == L10n.errorLabel)
        await driver.tapAlertButton()
    }

    /// The help button opens the sounds documentation in the browser.
    @Test func helpOpensTheSoundsDocumentation() async throws {
        try await RecordingURLOpener.with { opener in
            let driver = await makeDriver()
            defer { driver.close() }
            try #require(!driver.barButtons.isEmpty)
            await driver.tapBarButton(0)
            #expect(opener.openedURLs.map(\.url.absoluteString) == [
                "https://companion.home-assistant.io/app/ios/notifications-sounds",
            ])
        }
    }

    // MARK: - Row actions

    /// Writes an empty sound named so it sorts first into `Library/Sounds`, and returns it with the
    /// row it is listed at in its section.
    private func seededSound(suffix: String, system: Bool = false) throws -> (url: URL, row: Int) {
        let viewModel = NotificationSoundsViewModel()
        let url = try viewModel.librarySoundsURL()
            .appendingPathComponent("0000-c2-\(UUID().uuidString)\(suffix)")
        try Data("x".utf8).write(to: url)
        viewModel.loadSounds()
        let row = try #require((system ? viewModel.system : viewModel.imported).firstIndex(of: url))
        return (url, row)
    }

    /// Swiping an imported sound away deletes its file.
    @Test func swipingAnImportedSoundDeletesIt() async throws {
        try await LibrarySoundsFolder.preserved {
            let sound = try seededSound(suffix: ".wav")
            let driver = await makeDriver()
            defer { driver.close() }

            try await #require(driver.swipeToDelete(IndexPath(item: sound.row, section: 1)))
            #expect(!FileManager.default.fileExists(atPath: sound.url.path))
            #expect(driver.alert == nil)
        }
    }

    /// Swiping away a sound whose file is already gone reports why it could not be deleted.
    @Test func swipingAMissingSoundReportsTheError() async throws {
        try await LibrarySoundsFolder.preserved {
            let sound = try seededSound(suffix: ".wav")
            let driver = await makeDriver()
            defer { driver.close() }
            try FileManager.default.removeItem(at: sound.url)

            try await #require(driver.swipeToDelete(IndexPath(item: sound.row, section: 1)))
            await #expect(driver.waitUntil { driver.alert != nil })
            #expect(driver.alert?.title == L10n.errorLabel)
            await driver.tapAlertButton()
        }
    }

    /// The system sounds can be swiped away too, and a missing one reports the error.
    @Test func swipingSystemSoundsDeletesThem() async throws {
        try await LibrarySoundsFolder.preserved {
            _ = try seededSound(suffix: ".caf", system: true)
            _ = try seededSound(suffix: ".caf", system: true)
            // Both are listed now, so their rows are known.
            let listed = NotificationSoundsViewModel()
            listed.loadSounds()
            let seeded = listed.system.enumerated().filter { $0.element.lastPathComponent.hasPrefix("0000-c2-") }
            try #require(seeded.count == 2)
            let (missingRow, missingURL) = (seeded[0].offset, seeded[0].element)
            let (soundRow, soundURL) = (seeded[1].offset, seeded[1].element)
            let driver = await makeDriver()
            defer { driver.close() }
            await driver.selectSegment(2)
            await #expect(driver.waitUntil { driver.rowCount(inSection: 1) < 50 })

            try FileManager.default.removeItem(at: missingURL)
            try await #require(driver.swipeToDelete(IndexPath(item: missingRow, section: 1)))
            await #expect(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton()

            try await #require(driver.swipeToDelete(IndexPath(item: soundRow, section: 1)))
            #expect(!FileManager.default.fileExists(atPath: soundURL.path))
        }
    }

    /// Importing a custom sound opens the file picker; the picked file is converted into the sounds
    /// folder, and one that cannot be converted is reported.
    @Test func importingACustomSoundConvertsThePickedFile() async throws {
        try await LibrarySoundsFolder.preserved {
            let driver = await makeDriver()
            defer { driver.close() }
            let folder = FileManager.default.temporaryDirectory
                .appendingPathComponent("c2-picked-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: folder) }
            let bundled = try #require(Bundle.main.urls(forResourcesWithExtension: "wav", subdirectory: nil)?.first)
            let picked = folder.appendingPathComponent("0000-c2-picked.wav")
            try FileManager.default.copyItem(at: bundled, to: picked)
            let broken = folder.appendingPathComponent("0000-c2-broken.mp3")
            try Data("not a sound".utf8).write(to: broken)

            for (url, fails) in [(picked, false), (broken, true)] {
                // "Import custom sound" comes right before "Import from file sharing".
                await driver.tapRow(IndexPath(item: driver.rowCount(inSection: 1) - 2, section: 1))
                await #expect(driver.waitUntil { driver.presented is UIDocumentPickerViewController })
                let picker = try #require(driver.presented as? UIDocumentPickerViewController)
                picker.delegate?.documentPicker?(picker, didPickDocumentsAt: [url])
                await driver.dismissPresented()
                if fails {
                    await #expect(driver.waitUntil(timeout: 30) { driver.alert != nil })
                    #expect(driver.alert?.title == L10n.errorLabel)
                    await driver.tapAlertButton()
                } else {
                    let converted = try NotificationSoundsViewModel().librarySoundsURL()
                        .appendingPathComponent("0000-c2-picked.wav")
                    await #expect(driver.waitUntil(timeout: 30) {
                        FileManager.default.fileExists(atPath: converted.path)
                    })
                }
            }
        }
    }

    /// On the Mac, the open folder button reveals the sounds folder.
    @Test func theMacOpensTheSoundsFolder() async throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        try await RecordingURLOpener.with { opener in
            let driver = await makeDriver()
            defer { driver.close() }
            await driver.tapRow(IndexPath(item: 1, section: 1))
            let folder = try NotificationSoundsViewModel().librarySoundsURL()
            #expect(opener.openedURLs.map(\.url) == [folder])
        }
    }
}
