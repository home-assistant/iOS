#if os(tvOS)
import Foundation
@testable import HADashboardTVKit
import Testing

@MainActor
struct TVGraphMomentTests {
    /// 15 June 2026, at noon.
    private let date = Date(timeIntervalSince1970: 1_781_524_800)

    private func text(step: TimeInterval) -> String {
        TVGraphMoment.text(date, step: step, presenter: TVDashboardPreviewFixtures.context.presenter)
    }

    @Test func aMonthlyGraphNamesTheMonth() {
        #expect(text(step: 2_629_800) == "June 2026")
    }

    @Test func aDailyGraphNamesTheDay() {
        #expect(text(step: 86400).contains("15"))
        #expect(!text(step: 86400).contains(":"))
    }

    @Test func aFinerGraphSaysTheTime() {
        #expect(text(step: 900).contains(":"))
    }
}
#endif
