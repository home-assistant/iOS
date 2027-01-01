@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

struct AutomationRepeatTypeTests {
    private static let written: [(options: HADashboardValue, type: AutomationRepeatType)] = [
        (["count": 3], .count),
        (["while": [], "sequence": []], .while),
        (["until": []], .until),
        (["for_each": ["a"]], .forEach),
        (["sequence": []], .count),
        (.null, .count),
    ]

    @Test func isReadFromTheKeyThatSaysIt() {
        for (options, type) in Self.written {
            #expect(AutomationRepeatType(options: options) == type)
        }
    }

    @Test func startsWithWhatTheFrontendDoes() {
        #expect(AutomationRepeatType.count.initialValue == 2)
        #expect(AutomationRepeatType.forEach.initialValue == [])
        #expect(AutomationRepeatType.allCases.map(\.rawValue) == ["count", "while", "until", "for_each"])
    }
}
