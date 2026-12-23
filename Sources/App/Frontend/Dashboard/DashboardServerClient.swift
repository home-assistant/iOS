import AppIntents
import HAKit
import Shared
import UIKit

/// What a dashboard asks of its server while it is drawn: the past of an entity, a forecast, a
/// picture, and the actions its cards carry out.
///
/// It knows nothing of which dashboard is asking or how it is shown: a card hands the context a
/// request, and whoever owns the context answers it with this. Every request is an App Intent of
/// its own (``DashboardServerAppIntent``); this runs them and reads their replies. Only a
/// forecast is a subscription, which an intent cannot carry.
@MainActor
struct DashboardServerClient {
    let server: Server

    private var serverId: String {
        server.identifier.rawValue
    }

    // MARK: - Actions

    /// Does what tapping an entity does: its domain's main action, which for most is a toggle (a
    /// lock locks, a cover closes, a scene runs).
    ///
    /// - Parameter state: the state the entity is in, which decides which way it goes.
    func toggle(entityId: String, state: String) {
        let intent = ToggleDashboardEntityAppIntent(serverId: serverId, entityId: entityId, state: state)
        Task {
            do {
                _ = try await intent.perform()
            } catch {
                Current.Log.error("Dashboard: toggling \(entityId) failed: \(error)")
                // An action that failed is felt, as in the frontend's `handleAction`.
                Current.impactFeedback.notificationOccurred(.error)
            }
        }
    }

    /// Performs an action a card or a row is configured with.
    func perform(_ call: HADashboardServiceCall) {
        let intent = PerformDashboardActionAppIntent(
            serverId: serverId,
            action: "\(call.domain).\(call.service)",
            target: call.target?.jsonText,
            data: call.data?.jsonText
        )
        Task {
            do {
                _ = try await intent.perform()
            } catch {
                Current.Log.error("Dashboard: \(call.domain).\(call.service) failed: \(error)")
                Current.impactFeedback.notificationOccurred(.error)
            }
        }
    }

    // MARK: - History

    /// The most points a card's line is drawn from: more than a card is points wide adds nothing.
    private static let historyPointLimit = 96

    /// Every state an entity was in over the last hours, with when it entered each, oldest first.
    func stateHistory(of entityId: String, hours: Int) async -> [DashboardHistoryPoint] {
        let start = Date().addingTimeInterval(-Double(max(hours, 1)) * 3600)
        let reply = try? await GetEntityHistoryAppIntent(serverId: serverId, entityId: entityId, hours: hours)
            .perform().value
        return (HADashboardValue(jsonText: reply)?[entityId]?.arrayValue ?? []).compactMap { entry in
            guard let state = entry["s"]?.stringValue, let changed = entry["lu"]?.doubleValue else {
                return nil
            }
            // The first entry is the state the period opened in, which began before it.
            return DashboardHistoryPoint(date: max(Date(timeIntervalSince1970: changed), start), state: state)
        }
    }

    /// The numbers an entity's state went through, oldest first, thinned to what a small graph
    /// can show. They are the states as they changed, not samples at even intervals, which is close
    /// enough for the shape of a line.
    func history(of entityId: String, hours: Int) async -> [Double] {
        let numbers = await stateHistory(of: entityId, hours: hours).compactMap { Double($0.state) }
        guard numbers.count > Self.historyPointLimit else {
            return numbers
        }
        let stride = Double(numbers.count) / Double(Self.historyPointLimit)
        return (0 ..< Self.historyPointLimit).map { numbers[Int(Double($0) * stride)] }
    }

    /// The statistics the recorder keeps of an entity over the last hours, oldest first. `nil`
    /// when it keeps none: the frontend asks which entities have statistics before it draws from
    /// them.
    func statistics(of entityId: String, hours: Int) async -> [DashboardStatisticsPoint]? {
        let metadata = try? await GetStatisticsMetadataAppIntent(serverId: serverId, statisticIds: [entityId])
            .perform().value
        guard HADashboardValue(jsonText: metadata)?.arrayValue?.isEmpty == false else {
            return nil
        }
        let reply = try? await GetStatisticsAppIntent(serverId: serverId, statisticIds: [entityId], hours: hours)
            .perform().value
        return (HADashboardValue(jsonText: reply)?[entityId]?.arrayValue ?? [])
            .compactMap(DashboardStatisticsPoint.init)
    }

    /// How much a set of statistics grew over a stretch, part by part. `nil` when the server could
    /// not be asked.
    func energyChanges(of statisticIds: [String], in interval: DateInterval, period: String) async -> EnergyChanges? {
        guard !statisticIds.isEmpty else {
            return EnergyChanges(byStatistic: [:])
        }
        do {
            let reply = try await GetEnergyStatisticsAppIntent(
                serverId: serverId,
                statisticIds: statisticIds,
                start: interval.start,
                end: interval.end,
                period: period
            ).perform().value
            return HADashboardValue(jsonText: reply).map(EnergyChanges.init(value:))
        } catch {
            Current.Log.error("Dashboard: reading energy statistics failed: \(error)")
            return nil
        }
    }

    /// The cost sensor core keeps for each energy source priced by an entity or a number, by
    /// the statistic it prices. Empty when the server did not answer.
    func energyCostSensors() async -> [String: String] {
        let reply = try? await GetEnergyInfoAppIntent(serverId: serverId).perform().value
        return (HADashboardValue(jsonText: reply)?["cost_sensors"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
    }

    /// What a set of statistics are called and measured in, by statistic.
    func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)] {
        guard !statisticIds.isEmpty else {
            return [:]
        }
        let reply = try? await GetStatisticsMetadataAppIntent(serverId: serverId, statisticIds: statisticIds)
            .perform().value
        return Self.statisticsMetadata(fromReply: reply)
    }

    /// Reads `recorder/get_statistics_metadata`'s reply: each statistic's name and unit, by statistic.
    nonisolated static func statisticsMetadata(fromReply reply: String?) -> [String: (name: String?, unit: String?)] {
        var metadata: [String: (name: String?, unit: String?)] = [:]
        for item in HADashboardValue(jsonText: reply)?.arrayValue ?? [] {
            guard let id = item["statistic_id"]?.stringValue else {
                continue
            }
            // The unit the statistic is kept in, or else the one it is shown in.
            let unit = item["statistics_unit_of_measurement"]?.stringValue
                ?? item["display_unit_of_measurement"]?.stringValue
            metadata[id] = (item["name"]?.stringValue, unit)
        }
        return metadata
    }

    /// What a set of entities did over the last hours, newest first.
    func logbook(of entityIds: [String], hours: Int) async -> [HADashboardValue] {
        guard !entityIds.isEmpty else {
            return []
        }
        let reply = try? await GetLogbookAppIntent(serverId: serverId, entityIds: entityIds, hours: hours)
            .perform().value
        return (HADashboardValue(jsonText: reply)?.arrayValue ?? []).reversed()
    }

    /// Every state a set of entities was in over a stretch of time, with when it entered each,
    /// oldest first, by entity. `nil` when the server could not be asked.
    func stateHistory(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]? {
        guard !entityIds.isEmpty else {
            return [:]
        }
        do {
            let reply = try await GetHistoryPeriodAppIntent(
                serverId: serverId,
                entityIds: entityIds,
                start: interval.start,
                end: interval.end
            ).perform().value
            var history: [String: [DashboardHistoryPoint]] = [:]
            for (entityId, entries) in HADashboardValue(jsonText: reply)?.objectValue ?? [:] {
                history[entityId] = (entries.arrayValue ?? []).compactMap { entry in
                    guard let state = entry["s"]?.stringValue, let changed = entry["lu"]?.doubleValue else {
                        return nil
                    }
                    // The first entry is the state the stretch opened in, which began before it.
                    return DashboardHistoryPoint(
                        date: max(Date(timeIntervalSince1970: changed), interval.start),
                        state: state
                    )
                }
            }
            return history
        } catch {
            Current.Log.error("Dashboard: reading history failed: \(error)")
            return nil
        }
    }

    /// What happened over a stretch of time, newest first: to a set of entities, or anywhere in
    /// the home when the set is empty. `nil` when the server could not be asked.
    func logbook(of entityIds: [String], in interval: DateInterval, contextId: String? = nil) async
        -> [HADashboardValue]? {
        do {
            let reply = try await GetLogbookPeriodAppIntent(
                serverId: serverId,
                entityIds: entityIds,
                start: interval.start,
                end: interval.end,
                contextId: contextId
            ).perform().value
            return (HADashboardValue(jsonText: reply)?.arrayValue ?? []).reversed()
        } catch {
            Current.Log.error("Dashboard: reading the logbook failed: \(error)")
            return nil
        }
    }

    // MARK: - An entity's own screens

    /// What an entity has to do with, by kind.
    func relatedItems(of entityId: String) async -> HADashboardValue? {
        let reply = try? await GetRelatedItemsAppIntent(serverId: serverId, entityId: entityId).perform().value
        return HADashboardValue(jsonText: reply)
    }

    /// An entity's entry in the entity registry, in full.
    func entitySettings(of entityId: String) async -> HADashboardValue? {
        let reply = try? await GetEntityRegistryEntryAppIntent(serverId: serverId, entityId: entityId)
            .perform().value
        return HADashboardValue(jsonText: reply)
    }

    /// The units a sensor or a number of a device class can be shown in.
    func convertibleUnits(for domain: Domain, deviceClass: String) async -> [String] {
        let reply = try? await GetConvertibleUnitsAppIntent(
            serverId: serverId,
            isNumber: domain == .number,
            deviceClass: deviceClass
        ).perform().value
        return HADashboardValue(jsonText: reply)?["units"]?.stringArrayValue ?? []
    }

    /// The id an entity would have if nobody had changed it.
    func automaticEntityId(of entityId: String) async -> String? {
        let reply = try? await GetAutomaticEntityIdsAppIntent(serverId: serverId, entityIds: [entityId])
            .perform().value
        return HADashboardValue(jsonText: reply)?[entityId]?.stringValue
    }

    /// Where an add-on's interface is served on the server and a session that lets a web view
    /// load it, keeping alive the session from last time when there is one.
    func addonIngress(slug: String, session: String?) async -> (path: String, session: String)? {
        do {
            let reply = try await GetAddonIngressAppIntent(serverId: serverId, slug: slug, session: session)
                .perform().value
            let value = HADashboardValue(jsonText: reply)
            guard let path = value?["url"]?.stringValue, let session = value?["session"]?.stringValue else {
                return nil
            }
            return (path, session)
        } catch {
            Current.Log.error("Dashboard: opening the add-on \(slug) failed: \(error)")
            return nil
        }
    }

    /// A script as it was written: its description and the fields it asks for.
    func scriptConfiguration(of entityId: String) async -> HADashboardValue? {
        let reply = try? await GetScriptConfigurationAppIntent(serverId: serverId, entityId: entityId)
            .perform().value
        return HADashboardValue(jsonText: reply)?["config"]
    }

    /// Changes fields of an entity's entry in the entity registry.
    ///
    /// - Returns: what went wrong, in words, or `nil` when the server took the change.
    func saveEntitySettings(of entityId: String, changes: [String: HADashboardValue]) async -> String? {
        guard let json = HADashboardValue.object(changes).jsonText else {
            return L10n.AppIntents.Error.invalidResponse
        }
        do {
            _ = try await UpdateEntityRegistryEntryAppIntent(serverId: serverId, entityId: entityId, changes: json)
                .perform()
            return nil
        } catch {
            Current.Log.error("Dashboard: saving the settings of \(entityId) failed: \(error)")
            return error.localizedDescription
        }
    }

    /// Removes an entity's entry from the entity registry. Answers with what went wrong, or `nil`
    /// when it worked.
    func removeEntity(_ entityId: String) async -> String? {
        do {
            _ = try await RemoveEntityRegistryEntryAppIntent(serverId: serverId, entityId: entityId).perform()
            return nil
        } catch {
            Current.Log.error("Dashboard: removing \(entityId) failed: \(error)")
            return error.localizedDescription
        }
    }

    /// Ignores one of the integrations' issues, or stops ignoring it. The error to say when it
    /// failed.
    func ignoreRepairsIssue(domain: String, issueId: String, ignore: Bool) async -> String? {
        do {
            _ = try await IgnoreRepairsIssueAppIntent(
                serverId: serverId,
                domain: domain,
                issueId: issueId,
                ignore: ignore
            ).perform()
            return nil
        } catch {
            Current.Log.error("Dashboard: ignoring \(domain).\(issueId) failed: \(error)")
            return error.localizedDescription
        }
    }

    /// Ignores a device an integration discovered. The error to say when it failed.
    func ignoreConfigFlow(_ flowId: String, title: String) async -> String? {
        do {
            _ = try await IgnoreConfigFlowAppIntent(serverId: serverId, flowId: flowId, title: title).perform()
            return nil
        } catch {
            Current.Log.error("Dashboard: ignoring flow \(flowId) failed: \(error)")
            return error.localizedDescription
        }
    }

    // MARK: - Forecasts

    /// A weather entity's forecast, which the server only gives to a subscription. It lasts as
    /// long as the stream is read.
    func forecasts(of entityId: String, type: String) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: .weatherForecast,
                data: ["entity_id": entityId, "forecast_type": type],
                failed: { error in
                    Current.Log.error("Dashboard: following a forecast failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message["forecast"]?.arrayValue ?? [])
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Follows a to-do list's items for as long as the stream is read.
    func todoItems(of entityId: String) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: .todoItems,
                data: ["entity_id": entityId],
                failed: { error in
                    Current.Log.error("Dashboard: following a to-do list failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message["items"]?.arrayValue ?? [])
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Has the server render a template for as long as the stream is read: what it renders to,
    /// then again whenever what it reads changes. Finishes when the server cannot render it.
    func renderTemplate(_ request: DashboardTemplateRequest) -> AsyncStream<DashboardTemplateResult> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: .renderTemplate,
                data: request.data.mapValues(\.anyValue),
                failed: { error in
                    Current.Log.error("Dashboard: rendering a template failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                if let result = DashboardTemplateResult(value: message) {
                    continuation.yield(result)
                }
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Follows a timer list's timers for as long as the stream is read: every timer after each
    /// message, the first one all of them and each after it one timer that changed.
    func timerListTimers(of entityId: String) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            var timers: [HADashboardValue] = []
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: .timerListItems,
                data: ["entity_id": entityId],
                failed: { error in
                    Current.Log.error("Dashboard: following a timer list failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                timers = TimerListMessage.applying(message, to: timers)
                continuation.yield(timers)
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Moves an item of a to-do list after another one. The error to say when it failed.
    func moveTodoItem(entityId: String, uid: String, previousUid: String?) async -> String? {
        do {
            _ = try await MoveTodoItemAppIntent(
                serverId: serverId,
                entityId: entityId,
                uid: uid,
                previousUid: previousUid
            ).perform()
            return nil
        } catch {
            Current.Log.error("Dashboard: moving a to-do item failed: \(error)")
            return error.localizedDescription
        }
    }

    /// Follows a calendar's events over a stretch for as long as the stream is read.
    func calendarEvents(of entityId: String, from start: Date, to end: Date) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let formatter = ISO8601DateFormatter()
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: .calendarEvents,
                data: [
                    "entity_id": entityId,
                    "start": formatter.string(from: start),
                    "end": formatter.string(from: end),
                ],
                failed: { error in
                    Current.Log.error("Dashboard: following a calendar failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message["events"]?.arrayValue ?? [])
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Adds, changes or removes an event. The error to say when it failed.
    func changeCalendarEvent(_ action: CalendarEventAction) async -> String? {
        let command: DashboardServerCommand = switch action {
        case .create: .createCalendarEvent
        case .update: .updateCalendarEvent
        case .delete: .deleteCalendarEvent
        }
        do {
            _ = try await ChangeCalendarEventAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: action.data.jsonText ?? "{}"
            ).perform()
            return nil
        } catch {
            Current.Log.error("Dashboard: changing a calendar event failed: \(error)")
            return error.localizedDescription
        }
    }

    // MARK: - Media

    /// A folder of the media a player offers, or the server's own media sources for this device:
    /// the root when `item` is `nil`. The error to say when it failed.
    func browseMedia(
        player: MediaBrowsePlayer,
        item: MediaBrowseItem?
    ) async -> Result<MediaBrowseItem, DashboardPanelError> {
        var data: [String: Any] = [:]
        let command: DashboardServerCommand
        switch player {
        case .thisDevice:
            command = .browseMediaSource
        case let .entity(entityId):
            command = .browseMediaPlayer
            data["entity_id"] = entityId
            if let item {
                data["media_content_type"] = item.contentType
            }
        }
        if let item {
            data["media_content_id"] = item.contentId
        }
        return await mediaReply(command, data: data).flatMap { value in
            MediaBrowseItem(value: value).map(Result.success) ?? .failure(DashboardPanelError(message: nil))
        }
    }

    /// Where a piece of the server's media can be fetched from, to play it here.
    func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError> {
        await mediaReply(.resolveMediaSource, data: ["media_content_id": contentId]).flatMap { value in
            ResolvedMedia(value: value).map(Result.success) ?? .failure(DashboardPanelError(message: nil))
        }
    }

    private func mediaReply(_ command: DashboardServerCommand, data: [String: Any]) async
        -> Result<HADashboardValue, DashboardPanelError> {
        do {
            let json = try JSONSerialization.data(withJSONObject: data)
            let reply = try await BrowseMediaAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: String(decoding: json, as: UTF8.self)
            ).perform().value
            guard let value = HADashboardValue(jsonText: reply) else {
                return .failure(DashboardPanelError(message: nil))
            }
            return .success(value)
        } catch {
            Current.Log.error("Dashboard: \(command.rawValue) failed: \(error)")
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    // MARK: - Profile

    /// Reads or changes what the profile shows: the server's reply, or what it said went wrong.
    func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let command: DashboardServerCommand = switch request {
        case .currentUser: .currentUser
        case .userData: .frontendUserData
        case .saveUserData: .setFrontendUserData
        case .themes: .themes
        case .panels: .panels
        case .dashboards: .lovelaceDashboards
        case .refreshTokens: .refreshTokens
        case .changePassword: .changePassword
        case .deleteRefreshToken: .deleteRefreshToken
        case .deleteAllRefreshTokens: .deleteAllRefreshTokens
        case .setRefreshTokenExpiry: .setRefreshTokenExpiry
        case .createLongLivedAccessToken: .createLongLivedAccessToken
        case .disableMFAModule: .deposeMFA
        case .updateOwnProfile: .updateOwnProfile
        }
        do {
            // A password or a token is in what is sent and what comes back: neither is logged.
            let reply = try await ProfileAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: request.data.jsonText ?? "{}"
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error("Dashboard: \(command.rawValue) failed: \(error)")
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    // MARK: - Recorder

    /// Sends one of the recorder's reads, and hands back its reply. `nil` when the server could
    /// not be asked.
    private func recorder(_ command: DashboardServerCommand, _ message: [String: HADashboardValue]) async
        -> HADashboardValue? {
        do {
            let reply = try await RecorderStatisticsAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: HADashboardValue.object(message).jsonText ?? "{}"
            ).perform().value
            return HADashboardValue(jsonText: reply)
        } catch {
            Current.Log.error("Dashboard: \(command.rawValue) failed: \(error)")
            return nil
        }
    }

    /// The statistics a `statistics-graph` card draws, by statistic, oldest first.
    func statisticsDuringPeriod(_ request: DashboardStatisticsRequest) async -> [String: [DashboardStatisticsPoint]]? {
        guard let reply = await recorder(.statistics, request.message) else {
            return nil
        }
        return (reply.objectValue ?? [:]).mapValues { ($0.arrayValue ?? []).compactMap(DashboardStatisticsPoint.init) }
    }

    /// The figures a `statistic` card shows, by their names.
    func statisticDuringPeriod(_ request: DashboardStatisticRequest) async -> [String: Double]? {
        guard let reply = await recorder(.statisticDuringPeriod, request.message) else {
            return nil
        }
        return (reply.objectValue ?? [:]).compactMapValues(\.doubleValue)
    }

    /// What some statistics are called and measured in, by statistic.
    func statisticsMetadata(_ statisticIds: [String]) async -> [String: DashboardStatisticMetadata] {
        guard !statisticIds.isEmpty,
              let reply = await recorder(
                  .statisticsMetadata,
                  ["statistic_ids": .array(statisticIds.map { .string($0) })]
              ) else {
            return [:]
        }
        return Dictionary(
            (reply.arrayValue ?? []).compactMap(DashboardStatisticMetadata.init).map { ($0.statisticId, $0) },
            uniquingKeysWith: { first, _ in first }
        )
    }

    // MARK: - Registries

    /// Reads what the settings' pages about the home's registries show: the server's reply, or
    /// what it said went wrong.
    func config(_ request: ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let command: DashboardServerCommand = switch request {
        case .areas: .areaRegistry
        case .floors: .floorRegistry
        case .devices: .deviceRegistry
        case .entities: .fullEntityRegistry
        case .configEntries: .configEntries
        case .labels: .labelRegistry
        case .categories: .categoryRegistry
        case .tags: .tags
        case .persons: .persons
        case .zones: .zones
        case .users: .users
        case .related: .related
        case .automationConfiguration: .automationConfiguration
        case .scriptConfiguration: .scriptConfiguration
        }
        do {
            let reply = try await ConfigPanelAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: request.data.jsonText ?? "{}"
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error("Dashboard: \(command.rawValue) failed: \(error)")
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    // MARK: - Data entry flows

    /// Asks what the pages that run data entry flows ask: a flow's step over REST through the
    /// flows' hidden App Intent, the integrations to add, or a flow's words in `language`.
    func dataEntryFlow(
        _ request: DataEntryFlowServerRequest,
        language: String
    ) async -> Result<HADashboardValue, DashboardPanelError> {
        do {
            let reply: String?
            switch request {
            case .integrationDescriptions:
                reply = try await ConfigPanelAppIntent(
                    serverId: serverId,
                    command: .integrationDescriptions,
                    dataJSON: "{}"
                ).perform().value
            case let .translations(category, integrations):
                reply = try await GetFrontendTranslationsAppIntent(
                    serverId: serverId,
                    language: language,
                    category: category,
                    integrations: integrations
                ).perform().value
            case .create, .fetch, .submit, .delete, .flowHandlers:
                // The intent refuses a request that is none of the flows'.
                reply = try await DataEntryFlowAppIntent(
                    serverId: serverId,
                    method: request.method?.rawValue ?? "",
                    path: request.path ?? "",
                    bodyJSON: request.body?.jsonText ?? "{}"
                ).perform().value
            }
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error("Dashboard: a data entry flow's request failed: \(Self.loggedReason(error))")
            return .failure(DashboardPanelError(message: Self.flowErrorMessage(error)))
        }
    }

    /// What the server said went wrong with a flow's request: the `message` of the JSON it answers
    /// a refused request with (`Invalid handler specified`), else the error's own description.
    nonisolated static func flowErrorMessage(_ error: Error) -> String {
        if case let HomeAssistantRESTError.unacceptableStatus(_, body) = error,
           let body, let value = HADashboardValue(jsonText: body),
           let message = value["message"]?.stringValue, !message.isEmpty {
            return message
        }
        return error.localizedDescription
    }

    /// What is logged of a request that failed: the server can quote what it refused, a password
    /// among it, in its answer, so of an answer only its status or its code is logged.
    nonisolated static func loggedReason(_ error: Error) -> String {
        switch error {
        case let HomeAssistantRESTError.unacceptableStatus(code, _): "HTTP \(code)"
        case let HAError.external(refusal): refusal.code
        default: "\(error)"
        }
    }

    // MARK: - System and developer tools

    /// Reads what a system page shows, or asks the server to do what it offers, through the
    /// system pages' hidden App Intent. The log file is read over REST, as the frontend reads it.
    func system(_ request: SystemServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard let command = Self.command(for: request) else {
            return request == .checkConfiguration ? await checkConfiguration() : await errorLog()
        }
        do {
            let reply = try await SystemAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: request.data.jsonText ?? "{}"
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error("Dashboard: \(command.rawValue) failed: \(error)")
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    /// The command a system page's request is sent as; `nil` for the log file, which is no command.
    static func command(for request: SystemServerRequest) -> DashboardServerCommand? {
        switch request {
        case .coreConfiguration: .serverConfiguration
        case .systemLog: .systemLog
        case .errorLog, .checkConfiguration: nil
        case .network: .network
        case .networkURLs: .networkURLs
        case .hardware: .hardwareInfo
        case .supervisor: .supervisorAPI
        case .databaseUsage: .databaseUsage
        case .backups: .backupInfo
        case .createBackup: .generateBackup
        case .analytics: .analytics
        case .setAnalytics: .setAnalyticsPreferences
        case .assistPipelines: .assistPipelines
        case .exposedEntities: .exposedEntities
        case .dashboards: .lovelaceDashboards
        case .panels: .panels
        case .actions: .services
        case .performAction: .executeScript
        case .statisticIds: .statisticIds
        case .validateStatistics: .validateStatistics
        case .integrationSetups: .integrationSetupInfo
        case .fireEvent: .fireEvent
        case .parseSentences: .debugConversation
        case .setLocationName: .updateCoreConfiguration
        }
    }

    /// Checks the YAML configuration (`POST /api/config/core/check_config`), as the frontend does.
    private func checkConfiguration() async -> Result<HADashboardValue, DashboardPanelError> {
        do {
            let data = try await HomeAssistantRESTClient.send(
                server: server,
                method: .post,
                path: ["config", "core", "check_config"]
            )
            return .success((try? HADashboardValue(json: data)) ?? .null)
        } catch {
            Current.Log.error("Dashboard: checking the configuration failed: \(error)")
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    /// The server's log file (`GET /api/error_log`), as its text.
    private func errorLog() async -> Result<HADashboardValue, DashboardPanelError> {
        do {
            let data = try await HomeAssistantRESTClient.send(server: server, path: ["error_log"])
            return .success(.string(String(decoding: data, as: UTF8.self)))
        } catch {
            Current.Log.error("Dashboard: reading the log file failed: \(error)")
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    /// Follows the events of a type the server fires, or of every type when it is empty, for as
    /// long as the stream is read.
    func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: .events,
                data: eventType.isEmpty ? [:] : ["event_type": eventType],
                failed: { error in
                    Current.Log.error("Dashboard: listening to events failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message)
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Follows the server's startup for as long as the stream is read. A stream that ends before
    /// its first message is a server that tells nothing of its startup: one from before it could.
    func bootstrapProgress() -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: .bootstrapProgress,
                failed: { error in
                    Current.Log.info("Dashboard: the server tells nothing of its startup: \(error)")
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message)
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    // MARK: - Pictures

    /// A picture from the server, as the bytes of its file.
    func imageData(for source: DashboardImageSource) async -> Data? {
        let intent: GetDashboardPictureAppIntent
        switch source {
        case let .camera(entityId):
            intent = GetDashboardPictureAppIntent(serverId: serverId, cameraEntityId: entityId, path: nil)
        case let .serverPath(path):
            intent = GetDashboardPictureAppIntent(serverId: serverId, cameraEntityId: nil, path: path)
        }
        return try? await intent.perform().value?.data
    }
}
