@testable import HomeAssistant
import Shared
import SwiftUI
import Testing
import UIKit

/// The article's action opens its link in a Safari sheet.
@MainActor
struct WhatsNewArticleViewTests {
    @Test func theActionOpensItsLinkInASheet() async throws {
        let article = ArticleMessage(
            icon: .sfSymbol(.boltFill),
            title: "Energy widget",
            body: "A longer **Markdown** explanation of the change.",
            action: .init(title: "Learn more", url: URL(string: "http://127.0.0.1:9/whats-new")!)
        )
        let driver = await SwiftUIScreenDriver.show(
            WhatsNewArticleView(article: article),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        await #expect(driver.tapButton(titled: "Learn more"))
        await #expect(driver.waitUntil { driver.presented != nil })
        await driver.dismissPresented()
        #expect(driver.presented == nil)
    }
}
