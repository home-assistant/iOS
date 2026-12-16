@testable import HomeAssistant
import Security
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Seeds generic password items whose service sorts first, lays the keychain explorer out and opens
/// each seeded item, so the JSON, plain text and binary renderings all run.
///
/// `.sharedState`: the test writes the keychain.
@Suite(.sharedState)
@MainActor
struct KeychainExplorerViewTests {
    /// "!" sorts before every letter and digit, so these items make up the first section.
    private static let service = "!ha-tests-keychain-explorer"

    private func add(account: String, data: Data) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    private func removeSeededItems() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
        ]
        SecItemDelete(query as CFDictionary)
    }

    @Test func listsAndOpensEverySeededItem() async throws {
        defer { removeSeededItems() }
        add(account: "a-json", data: Data(#"{"token":"abc","expires":3600}"#.utf8))
        add(account: "b-text", data: Data("  first line\nsecond line  ".utf8))
        add(account: "c-binary", data: Data([0xFF, 0xFE, 0x00, 0x81]))
        add(account: "d-whitespace", data: Data("   ".utf8))

        let harness = await SettingsScreenHarness.show(KeychainExplorerView())
        await #expect(harness.waitUntil { harness.rows.count >= 4 })

        let seeded = harness.rows.filter { $0.section == 0 }
        #expect(seeded.count >= 4)
        var opened = 0
        for row in seeded {
            if await harness.push(row) {
                opened += 1
                await harness.pop()
            }
        }
        #expect(opened == seeded.count)
        #expect(harness.depth == 1)
        await harness.close()
    }

    // MARK: - Keychain answers

    private func labels(of copyMatching: @escaping KeychainExplorerView.CopyMatching) async -> [String] {
        let driver = await SwiftUIScreenDriver.show(KeychainExplorerView(copyMatching: copyMatching))
        defer { driver.close() }
        return await driver.accessibilityLabels()
    }

    /// A keychain that cannot be read shows why instead of the list.
    @Test func aFailedReadShowsTheError() async {
        let labels = await labels { _, _ in errSecInteractionNotAllowed }
        let message = SecCopyErrorMessageString(errSecInteractionNotAllowed, nil) as String? ?? ""
        #expect(labels.contains(L10n.Settings.Debugging.KeychainExplorer.loadErrorFormat(message)))
        #expect(!labels.contains(L10n.Settings.Debugging.KeychainExplorer.emptyState))
    }

    /// No items, an answer that is not a list, and items without a value all leave the list empty.
    @Test func nothingReadableShowsTheEmptyState() async {
        let answers: [KeychainExplorerView.CopyMatching] = [
            { _, _ in errSecItemNotFound },
            { _, result in
                result?.pointee = "not a list" as CFString
                return errSecSuccess
            },
            { _, result in
                result?.pointee = [[
                    kSecAttrService as String: "service",
                    kSecAttrAccount as String: "account",
                ]] as CFArray
                return errSecSuccess
            },
        ]
        for answer in answers {
            let labels = await labels(of: answer)
            #expect(labels.contains(L10n.Settings.Debugging.KeychainExplorer.emptyState))
        }
    }
}
