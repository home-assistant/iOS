@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

struct EntityStateSnippetViewSnapshotTests {
    private static let width: CGFloat = 340
    private static let height: CGFloat = 110

    @MainActor @Test func entityStateCard() {
        let view = EntityStateSnippetView(state: .previewLight)
            .frame(width: Self.width, height: Self.height)
            .background(Color(uiColor: .systemBackground))

        assertLightDarkSnapshots(
            of: view,
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: Self.width, height: Self.height)
        )
    }

    /// An icon the server named with an SF Symbol draws that symbol.
    @MainActor @Test func entityStateCardWithASymbolIcon() {
        assertCard(iconName: "lightbulb.fill")
    }

    /// An icon neither Material Design nor SF Symbols knows falls back to the power glyph.
    @MainActor @Test func entityStateCardWithAnUnknownIcon() {
        assertCard(iconName: "not-an-icon")
    }

    @MainActor private func assertCard(
        iconName: String,
        fileID: StaticString = #fileID,
        filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        var state = HAEntityStateAppEntity.previewLight
        state.iconName = iconName
        let view = EntityStateSnippetView(state: state)
            .frame(width: Self.width, height: Self.height)
            .background(Color(uiColor: .systemBackground))

        assertLightDarkSnapshots(
            of: view,
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: Self.width, height: Self.height),
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }
}
