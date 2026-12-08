import AppIntents

/// The scripts offered to the widget. With the template source the server is picked first, so only
/// that server's scripts are listed; the other sources pick no server and list every server's.
@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct WidgetDetailsScriptOptionsProvider: DynamicOptionsProvider {
    @IntentParameterDependency<WidgetDetailsAppIntent>(\.$source, \.$server)
    var config

    func results() async throws -> IntentItemCollection<IntentScriptEntity> {
        IntentScriptAppEntityQuery.scripts(serverId: config?.source == .template ? config?.server.id : nil)
    }
}
