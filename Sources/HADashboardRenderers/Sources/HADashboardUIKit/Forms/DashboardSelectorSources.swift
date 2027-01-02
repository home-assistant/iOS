import HADashboardRuntimeKit

/// What the fields of a form offer that the dashboard's context does not hold: the labels, the
/// integrations' entries, the statistics and the Assist pipelines, which a host reads from the
/// server for the forms it shows.
public struct DashboardSelectorSources: Equatable, Sendable {
    public var labels: [ConfigLabel]
    public var configEntries: [ConfigEntry]
    public var statistics: [StatisticSummary]
    public var pipelines: [AssistPipelineSummary]
    /// The pipeline used where none is named.
    public var preferredPipelineId: String?

    public init(
        labels: [ConfigLabel] = [],
        configEntries: [ConfigEntry] = [],
        statistics: [StatisticSummary] = [],
        pipelines: [AssistPipelineSummary] = [],
        preferredPipelineId: String? = nil
    ) {
        self.labels = labels
        self.configEntries = configEntries
        self.statistics = statistics
        self.pipelines = pipelines
        self.preferredPipelineId = preferredPipelineId
    }
}
