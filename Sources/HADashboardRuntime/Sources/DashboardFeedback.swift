/// What a tap on a dashboard is felt as, where the device can make it felt.
public enum DashboardFeedback: String, CaseIterable, Sendable {
    /// An action was carried out.
    case tap
    /// An action is asked about before it runs.
    case warning
}
