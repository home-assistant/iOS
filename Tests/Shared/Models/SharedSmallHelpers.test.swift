import Foundation
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit
import WebKit

/// Edge cases of small helpers: the branches their main tests don't reach.
@Suite(.isolatedEnvironment { $0.date = { Date(timeIntervalSince1970: 1_800_000_000) } })
struct SharedSmallHelpersTests {
    /// A button, input button or scene's state is when it was last pressed or activated.
    @Test func pressableStatesReadAsWhenTheyHappened() throws {
        let state = "2027-01-15T07:00:00+00:00"
        let described = Domain.button.localizedState(for: state)
        #expect(described == EntityTimestampFormatter.relativeDescription(for: state))
        #expect(described != state)
    }

    @Test func servicesNoDomainTogglesWithHaveNoActionName() {
        #expect(Service.toggle.toggleActionName == nil)
        #expect(Service.press.toggleActionName == nil)
    }

    /// A color without RGB components (a pattern) can't be judged, so it doesn't count as light.
    @Test func aPatternColorIsNotLight() {
        let pattern = UIColor(patternImage: UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in })
        #expect(!pattern.isLight)
        #expect(UIColor.white.isLight)
    }

    @Test func linksInAssistMarkdownAreUnderlined() throws {
        let item = AssistChatItem(content: "See [docs](https://www.home-assistant.io)", itemType: .output)
        let link = try #require(item.markdown.runs.first { $0.link != nil })
        #expect(link.underlineStyle == .single)
    }

    @Test func redactionScrubsInsideArraysAndKeepsOtherValues() {
        let input: [Any] = [["access_token": "secret"], 42]
        let scrubbed = LogRedaction.scrubValues(in: input) as? [Any]
        #expect((scrubbed?.first as? [String: Any])?["access_token"] as? String != "secret")
        #expect(scrubbed?.last as? Int == 42)
    }

    @Test func theDiskCacheTravelsThroughTheSwiftUIEnvironment() {
        var environment = EnvironmentValues()
        let cache = DiskCacheImpl()
        environment.diskCache = cache
        #expect(environment.diskCache as? DiskCacheImpl === cache)
    }

    @Test func watchRefreshSchedulingIsDoneAtOnceOnThePhone() {
        #expect(WatchBackgroundRefreshScheduler().schedule().value != nil)
    }

    /// Cleaning without naming data types cleans every kind of website data.
    @Test func cleaningTheCacheDefaultsToEveryDataType() {
        let handler = RecordingWebsiteDataStoreHandler()
        var completed = false
        handler.cleanCache { completed = true }
        #expect(handler.cleanedDataTypes == [WKWebsiteDataStore.allWebsiteDataTypes()])
        #expect(completed)
    }
}
