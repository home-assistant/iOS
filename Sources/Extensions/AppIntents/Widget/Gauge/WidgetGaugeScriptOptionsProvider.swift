import AppIntents

/// The scripts offered to the widget: the configuration's server's with the template source, every
/// server's otherwise. Each parameter is its own dependency, so a server still on its default does
/// not hide the source.
@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct WidgetGaugeScriptOptionsProvider: DynamicOptionsProvider {
    @IntentParameterDependency<WidgetGaugeAppIntent>(\.$source)
    var sourceConfig

    @IntentParameterDependency<WidgetGaugeAppIntent>(\.$server)
    var serverConfig

    func results() async throws -> IntentItemCollection<IntentScriptEntity> {
        IntentScriptAppEntityQuery.scripts(serverId: WidgetContentSourceAppEnum.scriptsServerId(
            source: sourceConfig?.source,
            selectedServerId: serverConfig?.server.id
        ))
    }
}
