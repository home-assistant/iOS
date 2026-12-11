@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The on-device voice picker: it renders a loading state, then a section per language once the
/// voice catalog has loaded, with the current choice checked.
@MainActor
struct TTSVoicePickerViewTests {
    private func collectionView(in view: UIView) -> UICollectionView? {
        if let collectionView = view as? UICollectionView {
            return collectionView
        }
        for subview in view.subviews {
            if let found = collectionView(in: subview) {
                return found
            }
        }
        return nil
    }

    /// What these tests wait for lands through the main queue, which other suites keep busy under
    /// load, so the deadline counts main-queue turns as well as time.
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        await LoadTolerantDeadline.waitUntil(condition)
    }

    @Test(arguments: [false, true])
    func rendersTheVoicesOnceTheCatalogLoads(selectsAVoice: Bool) async throws {
        let voices = await OnDeviceVoiceCatalog.voices()
        let selection = selectsAVoice ? voices.first?.identifier : nil
        let controller = UIHostingController(rootView: NavigationStack {
            TTSVoicePickerView(selectedVoiceIdentifier: .constant(selection))
        })
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 2000))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        controller.view.layoutIfNeeded()

        // The default voice is a section of its own; each language adds another once loaded.
        if !voices.isEmpty {
            let expectation1 = await waitUntil {
                controller.view.layoutIfNeeded()
                return (collectionView(in: controller.view)?.numberOfSections ?? 0) > 1
            }
            #expect(expectation1)
        }
        controller.view.layoutIfNeeded()
    }

    /// Hosts the picker with `searchTerm` typed in and returns the number of voice rows once the
    /// catalog has loaded, or nil if nothing matched in time.
    private func voiceRows(searchingFor searchTerm: String) async -> Int? {
        let controller = UIHostingController(rootView: NavigationStack {
            TTSVoicePickerView(selectedVoiceIdentifier: .constant(nil), searchTerm: searchTerm)
        })
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 4000))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        let loaded = await waitUntil {
            controller.view.layoutIfNeeded()
            return (collectionView(in: controller.view)?.numberOfSections ?? 0) > 1
        }
        guard loaded, let list = collectionView(in: controller.view) else { return nil }
        return (1 ..< list.numberOfSections).map { list.numberOfItems(inSection: $0) }.reduce(0, +)
    }

    /// Searching for a voice's name keeps only the voices whose name matches.
    @Test func searchingForAVoiceNameKeepsTheMatchingVoices() async throws {
        let voices = await OnDeviceVoiceCatalog.voices()
        let voice = try #require(voices.first)
        let matching = voices.filter { $0.name.localizedCaseInsensitiveContains(voice.name) }

        let rows = try await #require(voiceRows(searchingFor: voice.name))

        #expect(rows >= matching.count)
        #expect(rows < voices.count)
    }

    /// Searching for a language keeps every voice of that language.
    @Test func searchingForALanguageKeepsItsVoices() async throws {
        let voices = await OnDeviceVoiceCatalog.voices()
        let voice = try #require(voices.first)
        let languageName = try #require(Locale.current.localizedString(forIdentifier: voice.language))
        let inLanguage = voices.filter { $0.language == voice.language }

        let rows = try await #require(voiceRows(searchingFor: "  \(languageName)  "))

        #expect(rows >= inLanguage.count)
        #expect(rows < voices.count)
    }
}
