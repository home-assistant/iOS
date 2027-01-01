import HADashboardUIKit

/// The canned answers a group of pages gives ``DashboardSystemPagesPreviewHost``: a request's
/// answer by its call's key (``SystemPagesServerCall/key``), and what a subscription sends.
public struct SystemPagesPreviewAnswers {
    public var answers: [String: HADashboardValue]
    public var subscriptionMessages: [String: [HADashboardValue]]

    public init(answers: [String: HADashboardValue] = [:], subscriptionMessages: [String: [HADashboardValue]] = [:]) {
        self.answers = answers
        self.subscriptionMessages = subscriptionMessages
    }
}
