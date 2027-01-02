import CallbackURLKit
import CoreSpotlight
import Foundation
import HADevicePairing
import HAKit
import HAKit_PromiseKit
import PromiseKit
#if os(iOS)
import SafariServices
#endif
import Shared
import SwiftUI

class IncomingURLHandler {
    private(set) weak var coordinator: AppCoordinator!
    /// Shows a camera in the native player over the frontend. Replaced by tests, which have no
    /// frontend to present on.
    lazy var presentCamera: (_ entityId: String, _ serverId: String?) -> Void = { [weak self] entityId, serverId in
        self?.presentOverFrontend { frontend in
            frontend.cameraOverlayPresenter.show(entityId: entityId, serverId: serverId, on: frontend)
        }
    }

    /// Whether the App Labs native pages stand where the web frontend would. Replaced by tests.
    lazy var isNativeHomeEnabled: () -> Bool = {
        #if os(macOS)
        false
        #else
        NativeHomeState.shared.isEnabled
        #endif
    }

    /// Follows a My Home Assistant link in the native pages, once they are there to show where it
    /// leads; in Safari, as ever, should the frontend turn out to be the web one. Replaced by tests.
    lazy var openMyLinkNatively: (_ url: URL) -> Void = { [weak self] url in
        guard let self else { return }
        // The handler is held until there is a frontend: it is a throwaway made for this one link.
        presentOverFrontend { frontend in
            #if os(iOS)
            if let nativeFrontend = frontend as? NativeHomeFrontend {
                Task { @MainActor in
                    nativeFrontend.open(myLink: url)
                }
                return
            }
            #endif
            self.showMyInSafari(for: url)
        }
    }

    init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
        registerCallbackURLKitHandlers()
    }

    enum IncomingURLAction: String {
        case xCallbackURL = "x-callback-url"
        case callService = "call_service"
        case fireEvent = "fire_event"
        case sendLocation = "send_location"
        case assist
        case navigate
        case invite
        case createCustomWidget = "createcustomwidget"
        case camera
        case migration
        case settings
    }

    // swiftlint:disable cyclomatic_complexity
    @discardableResult
    func handle(url: URL) -> Bool {
        Current.Log
            .verbose(
                "Received URL: \(Self.isPairingCode(url) ? "the code of a device" : LogRedaction.redactQuery(of: url))"
            )
        var serviceData: [String: String] = [:]
        if let queryItems = url.queryItems {
            serviceData = queryItems
        }
        guard let host = url.host else { return true }

        // Universal / web links (e.g. `my.home-assistant.io`, including HACS "my" redirect links) can be
        // delivered through `onOpenURL` as well as `onContinueUserActivity` under the SwiftUI lifecycle.
        // They are not deep-link actions, so route them to the my-link handler instead of treating the
        // host as an `IncomingURLAction` (which would otherwise show a "not a valid route" error).
        // Restrict to web schemes since `showMy(for:)` presents an `SFSafariViewController`, which only
        // supports http/https; this also prevents a crafted `homeassistant://my.home-assistant.io/...`
        // from reaching Safari.
        if ["http", "https"].contains(url.scheme?.lowercased()) {
            if host.lowercased() == "my.home-assistant.io" {
                return showMy(for: url)
            }
            // Any other web link is one of the app's universal links on `www.home-assistant.io` (NFC tags,
            // `/ios/...?url=` links, `/get-mobile-app` from install QR codes), so route it the same way as
            // when it arrives as a user activity. One with nothing to route, like `/get-mobile-app`, was
            // only meant to open the app, which has happened.
            let activity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
            activity.webpageURL = url
            if !handle(userActivity: activity) {
                Current.Log.info("Opened by a web link with nothing to route: \(LogRedaction.redactQuery(of: url))")
            }
            return true
        }

        if let requestedAction = IncomingURLAction(rawValue: host.lowercased()) {
            switch requestedAction {
            case .xCallbackURL:
                return Manager.shared.handleOpen(url: url)
            case .callService:
                guard let callServiceTarget = callServiceTarget(from: url) else {
                    return true
                }
                confirmAction(
                    title: L10n.UrlHandler.CallService.Confirm.title,
                    message: L10n.UrlHandler.CallService.Confirm.message(callServiceTarget.fullServiceName),
                    handler: { self.callServiceURLHandler(callServiceTarget, serviceData) }
                )
            case .fireEvent:
                confirmAction(
                    title: L10n.UrlHandler.FireEvent.Confirm.title,
                    message: L10n.UrlHandler.FireEvent.Confirm.message(url.pathComponents[1]),
                    handler: { self.fireEventURLHandler(url, serviceData) }
                )
            case .sendLocation:
                confirmAction(
                    title: L10n.UrlHandler.SendLocation.Confirm.title,
                    message: L10n.UrlHandler.SendLocation.Confirm.message,
                    handler: { self.sendLocationURLHandler() }
                )
            case .migration:
                return handleMigration(url: url)
            case .camera:
                guard let entityId = serviceData["entityId"] else {
                    Current.Log.error("No entity found for open camera URL: \(LogRedaction.redactQuery(of: url))")
                    return false
                }
                let serverId = serviceData["serverId"]
                // Links made before the native player was reinstated can name any entity; anything that
                // isn't a camera still opens its more-info dialog.
                guard Domain(entityId: entityId) == .camera else {
                    guard let destination = AppConstants.openEntityDestinationURL(
                        entityId: entityId,
                        serverId: serverId ?? ""
                    ) else { return false }
                    return handle(url: destination)
                }
                presentCamera(entityId, serverId)
            case .navigate: // homeassistant://navigate/lovelace/dashboard
                guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
                    return false
                }

                components.scheme = nil
                components.host = nil

                let queryParameters = components.queryItems
                let isFromWidget = components.popWidgetAuthenticity()
                let serverId = components.queryItems?.first(where: { $0.name == "serverId" })?.value as? String
                // Strip `webhook_id` (a sender that couldn't resolve the server defers it to here)
                // so it doesn't leak into the navigated path.
                let webhookId = queryParameters?.first(where: { $0.name == "webhook_id" })?.value
                components.queryItems = components.queryItems?.filter { $0.name != "webhook_id" }
                if components.queryItems?.isEmpty == true {
                    components.queryItems = nil
                }
                let server = components.popWidgetServer(isFromWidget: isFromWidget)
                    ?? Current.servers.all.first(where: { $0.identifier.rawValue == serverId })
                    ?? webhookId.flatMap { Current.servers.server(forWebhookID: $0) }
                let isComingFromAppIntent: Bool = {
                    if let value = queryParameters?
                        .first(where: { $0.name == AppConstants.QueryItems.isComingFromAppIntent.rawValue })?.value {
                        return Bool(value) ?? false
                    } else {
                        return false
                    }
                }()

                // An explicit `url` query param (e.g. from a Live Activity tap) carries the raw
                // destination so it resolves exactly like a notification's url: relative HA paths
                // open in the frontend, external URLs open in the in-app browser.
                let explicitDestination = queryParameters?.first(where: { $0.name == "url" })?.value

                // A url-less tap (only a server, e.g. via webhook_id) opens that server's root
                // instead of being dropped when `components.url` is nil.
                let rawURL = explicitDestination ?? components.url?.absoluteString ?? ""

                #if os(iOS)
                if
                    let presenting = coordinator.presentedViewController,
                    presenting is SFSafariViewController {
                    // Dismiss my.* controller if it's on top - we don't get any other indication
                    presenting.dismiss(animated: true, completion: { [coordinator] in
                        coordinator?.openSelectingServer(
                            from: .deeplink,
                            urlString: rawURL,
                            skipConfirm: true,
                            queryParameters: queryParameters,
                            isComingFromAppIntent: false
                        )
                    })
                } else if let server {
                    coordinator.open(
                        from: .deeplink,
                        server: server,
                        urlString: rawURL,
                        skipConfirm: isFromWidget,
                        isComingFromAppIntent: isComingFromAppIntent
                    )
                } else {
                    coordinator.openSelectingServer(
                        from: .deeplink,
                        urlString: rawURL,
                        skipConfirm: isFromWidget,
                        queryParameters: queryParameters,
                        isComingFromAppIntent: isComingFromAppIntent
                    )
                }
                #else
                // A my.* link opens in the browser on the Mac, so there is nothing of ours on top to dismiss.
                if let server {
                    coordinator.open(
                        from: .deeplink,
                        server: server,
                        urlString: rawURL,
                        skipConfirm: isFromWidget,
                        isComingFromAppIntent: isComingFromAppIntent
                    )
                } else {
                    coordinator.openSelectingServer(
                        from: .deeplink,
                        urlString: rawURL,
                        skipConfirm: isFromWidget,
                        queryParameters: queryParameters,
                        isComingFromAppIntent: isComingFromAppIntent
                    )
                }
                #endif
            case .assist:
                guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
                      let queryParameters = components.queryItems else {
                    return false
                }

                let serverId = queryParameters.first(where: { $0.name == "serverId" })?.value ?? ""
                let pipelineId = queryParameters.first(where: { $0.name == "pipelineId" })?.value ?? ""
                let startlistening = Bool(
                    queryParameters.first(where: { $0.name == "startListening" })?
                        .value ?? "false"
                ) ?? true

                guard let server = Current.servers.all.first(where: {
                    $0.identifier.rawValue == serverId
                }) ?? Current.servers.all.first else { return false }

                let showAssist: (any WebFrontend) -> Void = { frontend in
                    #if os(iOS)
                    if let nativeFrontend = frontend as? NativeHomeFrontend {
                        // The App Labs native home has no web view to go through: Assist opens
                        // over its pages.
                        Task { @MainActor in
                            nativeFrontend.showAssist(
                                server: server,
                                pipelineId: pipelineId,
                                startsListening: startlistening
                            )
                        }
                        return
                    }
                    #endif
                    if let webViewController = frontend as? WebViewController {
                        webViewController.webViewExternalMessageHandler.showAssist(
                            server: server,
                            pipeline: pipelineId,
                            autoStartRecording: startlistening
                        )
                    }
                }
                if AssistSession.shared.inProgress {
                    Current.sceneManager.withFrontend(showAssist)
                } else {
                    presentOverFrontend(showAssist)
                }
            case .createCustomWidget:
                presentOverFrontend { frontend in
                    let mainView = CustomWidgetsListView()
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                CloseButton {
                                    frontend.dismissOverlayController(
                                        animated: true,
                                        completion: nil
                                    )
                                }
                            }
                        }
                    let controller = PlatformHostingController(rootView: AnyView(
                        NavigationStack {
                            mainView
                        }
                    ))
                    frontend.presentOverlayController(controller: controller, animated: true)
                }
            case .invite:
                // homeassistant://invite#url=http%3A%2F%2Fhomeassistant.local%3A8123
                Current.Log.verbose("Received Home Assistant invitation URL: \(LogRedaction.redactQuery(of: url))")
                guard let fragment = url.fragment else {
                    Current.Log.error("Home Assistant invitation does not contain a fragment (e.g. #url=...)")
                    return false
                }

                // Convert fragment into query items (#url=... -> ?url=...)
                let components = URLComponents(string: "?\(fragment)")
                let urlParam = components?.queryItems?.first(where: { $0.name == "url" })?.value

                let inviteUrl = URL(string: urlParam.orEmpty)

                Current.sceneManager.appCoordinator.done { coordinator in
                    coordinator.presentInvitation(url: inviteUrl)
                }
            case .settings:
                coordinator.showSettings()
            }
        } else {
            Current.Log.warning("Can't route incoming URL: \(LogRedaction.redactQuery(of: url))")
            showAlert(title: L10n.errorLabel, message: L10n.UrlHandler.NoService.message(url.host!))
        }
        return true
    }

    @discardableResult
    func handle(userActivity: NSUserActivity) -> Bool {
        // Before anything is logged: the link holds the address of a device at home.
        if let url = userActivity.webpageURL, PairingOffer.isOffer(url) {
            signInAppleTV(link: url)
            return true
        }
        if let url = userActivity.webpageURL, WatchPairingOffer.isOffer(url) {
            signInAppleWatch(link: url)
            return true
        }

        Current.Log.info(userActivity)

        if userActivity.activityType == CSSearchableItemActionType,
           let identifier = userActivity.userInfo?[CSSearchableItemActivityIdentifier] as? String {
            return handleSpotlightEntity(identifier: identifier)
        }

        switch Current.tags.handle(userActivity: userActivity) {
        case let .handled(type):
            showTagReadConfirmation(type: type)
            return true
        case let .requiresApproval(tag, type):
            showTagApproval(tag: tag, type: type)
            return true
        case let .open(url):
            // NFC-based URL
            return handle(url: url)
        case .unhandled:
            // not a tag
            if let url = userActivity.webpageURL, url.host?.lowercased() == "my.home-assistant.io" {
                return showMy(for: url)
            } else {
                return false
            }
        }
    }

    /// Opens the entity a tapped Spotlight result stands for. `ShowEntityDetailsAppIntent` handles this
    /// for the system, so this is the fallback for when the tap arrives as a user activity instead. The
    /// identifier is the indexed entity's id, which is what the local database keys its rows by.
    private func handleSpotlightEntity(identifier: String) -> Bool {
        guard let entity = HAAppEntity.entity(uniqueId: identifier),
              let url = AppConstants.openEntityOrCameraDestinationURL(
                  entityId: entity.entityId,
                  serverId: entity.serverId
              ) else {
            Current.Log.error("Can't route Spotlight entity \(identifier)")
            return false
        }
        return handle(url: url)
    }

    #if os(iOS)
    func handle(shortcutItem: UIApplicationShortcutItem) -> Promise<Void> {
        Current.backgroundTask(withName: BackgroundTask.shortcutItem.rawValue) { remaining -> Promise<Void> in
            switch shortcutItem.type {
            case HAApplicationShortcutItem.sendLocation.rawValue:
                return firstly {
                    Current.location.oneShotLocation(.AppShortcut, remaining)
                }.then { location in
                    when(fulfilled: Current.apis.map { api in
                        api.SubmitLocation(updateType: .AppShortcut, location: location, zone: nil)
                    })
                }.asVoid()
            case HAApplicationShortcutItem.openSettings.rawValue:
                if Current.isMac, Current.settingsStore.macNativeFeaturesOnly {
                    // Close window to avoid empty window left behind
                    let application = Current.sceneManager.application()
                    for scene in application.connectedScenes where scene is UIWindowScene {
                        application.requestSceneSessionDestruction(
                            scene.session,
                            options: nil,
                            errorHandler: nil
                        )
                    }
                }
                Current.sceneManager.activateAnyScene(for: .settings)
                return .value(())
            default:
                if let identifier = AppIconShortcutItemsUpdater.identifier(from: shortcutItem.type) {
                    return handleAppIconShortcut(identifier: identifier)
                }
                return .init(error: HomeAssistantAPI.APIError.notConfigured)
            }
        }
    }
    #endif

    private func handleAppIconShortcut(
        identifier: AppIconShortcutItemsUpdater.ShortcutIdentifier
    ) -> Promise<Void> {
        Promise { seal in
            let magicItemProvider = Current.magicItemProvider()
            magicItemProvider.loadInformation { [weak self] _ in
                guard let self else {
                    seal.reject(HomeAssistantAPI.APIError.notConfigured)
                    return
                }

                guard let config = try? AppIconShortcutConfig.config(),
                      let item = config.items.first(where: {
                          $0.serverId == identifier.serverId
                              && $0.id == identifier.itemId
                              && $0.type == identifier.itemType
                      }) else {
                    seal.reject(HomeAssistantAPI.APIError.notConfigured)
                    return
                }

                DispatchQueue.main.async {
                    self.performAppIconShortcut(item, provider: magicItemProvider).pipe { result in
                        switch result {
                        case .fulfilled:
                            seal.fulfill(())
                        case let .rejected(error):
                            seal.reject(error)
                        }
                    }
                }
            }
        }
    }

    private func performAppIconShortcut(_ item: MagicItem, provider: MagicItemProviderProtocol) -> Promise<Void> {
        // Opening the entity changes nothing, so it is never confirmed first.
        if item.customization?.requiresConfirmation == true, !item.widgetInteractionType.opensEntityInApp {
            return confirmAppIconShortcut(item, provider: provider)
        } else {
            return runAppIconShortcut(item, provider: provider)
        }
    }

    private func confirmAppIconShortcut(_ item: MagicItem, provider: MagicItemProviderProtocol) -> Promise<Void> {
        Promise { seal in
            let info = provider.getInfo(for: item)
            let name = info.map { item.name(info: $0) } ?? item.displayText ?? item.id
            confirmAction(
                title: L10n.Watch.Home.Run.Confirmation.title(name),
                message: "",
                handler: { [weak self] in
                    guard let self else {
                        seal.reject(HomeAssistantAPI.APIError.notConfigured)
                        return
                    }
                    runAppIconShortcut(item, provider: provider).pipe { result in
                        switch result {
                        case .fulfilled:
                            seal.fulfill(())
                        case let .rejected(error):
                            seal.reject(error)
                        }
                    }
                },
                cancelHandler: {
                    seal.fulfill(())
                }
            )
        }
    }

    private func runAppIconShortcut(_ item: MagicItem, provider: MagicItemProviderProtocol) -> Promise<Void> {
        if let customAction = customMagicItemAction(for: item) {
            return customAction
        }

        let interactionType = item.widgetInteractionType
        if case let .widgetURL(url) = interactionType {
            _ = handle(url: url)
            return .value(())
        }

        guard item.type != .folder else {
            return .init(error: HomeAssistantAPI.APIError.notConfigured)
        }

        guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == item.serverId }) else {
            Current.Log.error("Failed to get server for App Icon Shortcut magic item id: \(item.id)")
            return .init(error: HomeAssistantAPI.APIError.notConfigured)
        }

        if let info = provider.getInfo(for: item), let window = coordinator.window {
            Current.sceneManager.showFullScreenConfirm(
                icon: item.icon(info: info),
                text: item.name(info: info),
                onto: .value(window)
            )
        }

        switch interactionType {
        case let .appIntent(.toggle(entityId, domainString, _)):
            // The same state-aware toggle a widget tile runs, so a lock shortcut locks or unlocks
            // by the lock's state instead of doing nothing for want of one.
            guard let domain = Domain(rawValue: domainString),
                  let connection = Current.api(for: server)?.connection else {
                Current.Log.error("No connection to toggle App Icon Shortcut magic item id: \(item.id)")
                return .init(error: HomeAssistantAPI.APIError.notConfigured)
            }
            return Promise { seal in
                Task {
                    do {
                        try await EntityToggler.toggle(domain: domain, entityId: entityId, connection: connection)
                        seal.fulfill(())
                    } catch {
                        Current.Log.error(
                            "Failed to toggle App Icon Shortcut magic item id: \(item.id), error: \(error)"
                        )
                        seal.reject(error)
                    }
                }
            }
        case let .appIntent(.activate(entityId, domainString, _)):
            // The same request a widget tile's "Press", "Run" or "Trigger" sends, rather than the
            // item's own run, so an entity behaves the same from either place.
            guard let domain = Domain(rawValue: domainString),
                  let connection = Current.api(for: server)?.connection,
                  let request = HATypedRequest<HAResponseVoid>.mainAction(domain: domain, entityId: entityId) else {
                Current.Log.error("Cannot activate App Icon Shortcut magic item id: \(item.id)")
                return .init(error: HomeAssistantAPI.APIError.notConfigured)
            }
            return connection.send(request).promise.asVoid()
        case let .appIntent(.performAction(serverId, actionId, payload)):
            return performAction(serverId: serverId, actionId: actionId, payload: payload)
        case .appIntent(.refresh):
            return .value(())
        case .widgetURL, .appIntent:
            return Promise { seal in
                item.execute(on: server, source: .AppShortcut) { success, _ in
                    if success {
                        seal.fulfill(())
                    } else {
                        seal.reject(HomeAssistantAPI.APIError.notConfigured)
                    }
                }
            }
        }
    }

    private func customMagicItemAction(for item: MagicItem) -> Promise<Void>? {
        guard let action = item.action, action != .default else { return nil }

        switch action {
        case .default:
            return nil
        case .nothing:
            // There is no widget to reload from an app icon shortcut, so the tap ends here rather
            // than showing the confirmation overlay for a no-op.
            return .value(())
        case .toggle, .mainAction, .turnOn, .turnOff:
            // These resolve through the item's interaction type, the way a widget tile's do, so
            // falling through keeps the confirmation overlay and error handling.
            return nil
        case .moreInfoDialog:
            if let url = AppConstants.openEntityDestinationURL(entityId: item.id, serverId: item.serverId) {
                _ = handle(url: url)
            }
            return .value(())
        case let .url(urlString):
            guard let url = ItemAction.resolvedURL(from: urlString) else {
                Current.Log.error("App Icon Shortcut url action has no usable URL: \(urlString)")
                return .init(error: HomeAssistantAPI.APIError.notConfigured)
            }
            // The app's own deep links are handled in place; everything else belongs to whichever
            // app owns the scheme, the way the frontend hands a `url` action to the browser.
            if let scheme = url.scheme, AppConstants.deeplinkSchemes.contains(scheme) {
                _ = handle(url: url)
            } else {
                URLOpener.shared.open(url, options: [:], completionHandler: nil)
            }
            return .value(())
        case let .performAction(serverId, actionId, payload):
            return performAction(serverId: serverId, actionId: actionId, payload: payload)
        case let .navigate(path):
            var normalizedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)

            if URL(string: normalizedPath)?.scheme == nil {
                while normalizedPath.hasPrefix("/") {
                    normalizedPath.removeFirst()
                }
            }

            if let url = AppConstants.navigateDeeplinkURL(
                path: normalizedPath,
                serverId: item.serverId,
                avoidUnnecessaryReload: true
            ) {
                _ = handle(url: url)
            }
            return .value(())
        case let .runScript(serverId, scriptId):
            guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == serverId }) else {
                Current.Log.error("Failed to get server for App Icon Shortcut run script action id: \(scriptId)")
                return .init(error: HomeAssistantAPI.APIError.notConfigured)
            }
            return Promise { seal in
                MagicItem(id: scriptId, serverId: serverId, type: .script)
                    .execute(on: server, source: .AppShortcut) { success, _ in
                        if !success {
                            Current.Log.error("Failed to execute App Icon Shortcut run script action id: \(scriptId)")
                            seal.reject(HomeAssistantAPI.APIError.notConfigured)
                        } else {
                            seal.fulfill(())
                        }
                    }
            }
        case let .assist(serverId, pipelineId, startListening):
            if let url = AppConstants.assistDeeplinkURL(
                serverId: serverId,
                pipelineId: pipelineId,
                startListening: startListening
            ) {
                _ = handle(url: url)
            }
            return .value(())
        }
    }

    /// Calls `domain.service` with the action's stored JSON payload — the same work
    /// `PerformActionAppIntent` does for Shortcuts, reached through the transport-agnostic API it
    /// itself calls, since an app icon shortcut runs in the app rather than through App Intents.
    private func performAction(serverId: String, actionId: String, payload: String) -> Promise<Void> {
        guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == serverId }) else {
            Current.Log.error("Failed to get server for App Icon Shortcut perform action id: \(actionId)")
            return .init(error: HomeAssistantAPI.APIError.notConfigured)
        }
        let components = actionId.split(separator: ".")
        guard components.count == 2 else {
            Current.Log.error("App Icon Shortcut perform action id is not domain.service: \(actionId)")
            return .init(error: HomeAssistantAPI.APIError.notConfigured)
        }

        return Promise { seal in
            Task {
                do {
                    _ = try await AppIntentServerAPI.callAction(
                        server: server,
                        domain: String(components[0]),
                        service: String(components[1]),
                        data: Self.actionPayload(from: payload),
                        returnResponse: false
                    )
                    seal.fulfill(())
                } catch {
                    Current.Log.error(
                        "Failed to execute App Icon Shortcut perform action id: \(actionId), error: \(error)"
                    )
                    seal.reject(error)
                }
            }
        }
    }

    /// The action's data, as the JSON object the user typed. Anything unparseable sends no data
    /// rather than failing the run — the same tolerance the payload field's default `{}` implies.
    private static func actionPayload(from payload: String) -> [String: Any] {
        let trimmed = payload.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [:] }
        guard let object = try? JSONSerialization.jsonObject(with: Data(trimmed.utf8)) as? [String: Any] else {
            Current.Log.error("App Icon Shortcut perform action payload is not a JSON object, sending no data")
            return [:]
        }
        return object
    }

    /// Signs in the Apple TV whose QR code was opened with the system's camera.
    private func signInAppleTV(link: URL) {
        do {
            let offer = try PairingOffer(link: link.absoluteString)
            // An address can be entered in an app that is still being set up.
            presentSignIn(PlatformHostingController(rootView: AppleTVSignInView(offer: offer)))
        } catch {
            presentSignInError(title: L10n.Settings.AppleTv.Error.title, error: error)
        }
    }

    /// Signs in the Apple Watch whose QR code was opened with the system's camera.
    private func signInAppleWatch(link: URL) {
        do {
            let offer = try WatchPairingOffer(link: link.absoluteString)
            if Current.servers.all.isEmpty {
                MainActor.assumeIsolated { AppleWatchSignInStore.shared.pendingOffer = offer }
            }
            presentSignIn(PlatformHostingController(rootView: AppleWatchSignInView(offer: offer)))
        } catch {
            presentSignInError(title: L10n.Settings.AppleWatch.SignIn.Error.title, error: error)
        }
    }

    private func presentSignIn(_ controller: PlatformViewController) {
        guard !Current.servers.all.isEmpty else {
            // An app that is still being set up has no frontend.
            coordinator?.present(controller, animated: true, completion: nil)
            return
        }
        presentOverFrontend { frontend in
            frontend.presentOverlayController(controller: controller, animated: true)
        }
    }

    private func presentSignInError(title: String, error: Error) {
        // Not over the frontend: an app that is still being set up has none.
        coordinator?.present(alert: AppAlert(
            title: title,
            message: error.localizedDescription,
            actions: [.init(title: L10n.okLabel)]
        ))
    }

    /// Whether a link signs in a device at home, which is no one else's to read in a log.
    private static func isPairingCode(_ url: URL) -> Bool {
        PairingOffer.isOffer(url) || WatchPairingOffer.isOffer(url)
    }

    /// Clears whatever is on screen — SwiftUI sheets included — before handing the frontend to `present`.
    /// A link that opens the app to launch something has to take over from the content the user had open,
    /// otherwise presenting over the web view fails and the link looks ignored.
    ///
    /// The frontend is whichever is on screen: the web view, or the app's own pages with the App Labs
    /// native home on.
    private func presentOverFrontend(_ present: @escaping (any WebFrontend) -> Void) {
        // The handler is a throwaway created per incoming link, so the coordinator is captured up front
        // rather than reached through `self`, which is gone by the time the promise resolves.
        let appCoordinator: AppCoordinator? = coordinator
        Current.sceneManager.withFrontend { frontend in
            guard let appCoordinator else {
                present(frontend)
                return
            }
            appCoordinator.dismissPresentedContent {
                present(frontend)
            }
        }
    }

    /// Presents on top of everything currently on screen. Used for the transient prompts (confirmations,
    /// results, tag approval) that only need to be seen — unlike `presentOverFrontend(_:)` they don't take
    /// the screen over, so a sheet the user opened stays where it was.
    private func presentOnTopmost(_ controller: PlatformViewController, animated: Bool = true) {
        let appCoordinator: AppCoordinator? = coordinator
        Current.sceneManager.withFrontend { frontend in
            guard let appCoordinator else {
                #if os(macOS)
                frontend.presentOverlayController(controller: controller, animated: animated)
                #else
                if let webViewController = frontend as? UIViewController {
                    webViewController.present(controller, animated: animated, completion: nil)
                } else {
                    frontend.presentOverlayController(controller: controller, animated: animated)
                }
                #endif
                return
            }
            appCoordinator.present(controller, animated: animated, completion: nil)
        }
    }

    private func confirmAction(
        title: String,
        message: String,
        handler: @escaping () -> Void,
        cancelHandler: (() -> Void)? = nil
    ) {
        presentOnTopmost(AppAlert(title: title, message: message, actions: [
            .init(title: L10n.cancelLabel, style: .cancel) { cancelHandler?() },
            .init(title: L10n.yesLabel) { handler() },
        ]))
    }

    /// Shows an alert on top of everything currently on screen; see `presentOnTopmost(_:animated:)`.
    private func presentOnTopmost(_ alert: AppAlert) {
        #if os(macOS)
        if let coordinator {
            coordinator.present(alert: alert)
            return
        }
        Current.sceneManager.webViewControllerPromise.done { webViewController in
            alert
                .present(
                    on: webViewController.presentationWindow?.attachedSheet ?? webViewController
                        .presentationWindow
                )
        }
        #else
        presentOnTopmost(alert.makeAlertController())
        #endif
    }

    private func showTagApproval(tag: String, type: TagManagerHandleResult.HandledType) {
        // Built empty first so `onDismiss` can weakly reference the controller it lives in: it has to dismiss
        // this host specifically — not whatever is top-most, which may be an overlay that appeared above it.
        let controller = PlatformHostingController(rootView: AnyView(EmptyView()))
        controller.rootView = AnyView(TagApprovalSheet(
            tag: tag,
            onAllowOnce: { [weak self] in
                self?.fireApprovedTag(tag, type: type)
            },
            onAllowAlways: { [weak self] in
                AllowedTag.add(tag)
                self?.fireApprovedTag(tag, type: type)
            },
            onDismiss: { [weak controller] in
                #if os(macOS)
                controller?.dismissSheet()
                #else
                controller?.dismiss(animated: false)
                #endif
            }
        ))
        controller.presentsAsTransparentOverlay()
        presentOnTopmost(controller, animated: false)
    }

    private func fireApprovedTag(_ tag: String, type: TagManagerHandleResult.HandledType) {
        Current.tags.fireEvent(tag: tag).cauterize()
        showTagReadConfirmation(type: type)
    }

    private func showTagReadConfirmation(type: TagManagerHandleResult.HandledType) {
        let (icon, text) = tagConfirmationContent(type: type)
        guard let window = coordinator.window else { return }
        Current.sceneManager.showFullScreenConfirm(
            icon: icon,
            text: text,
            onto: .value(window)
        )
    }

    private func tagConfirmationContent(
        type: TagManagerHandleResult.HandledType
    ) -> (icon: MaterialDesignIcons, text: String) {
        switch type {
        case .nfc:
            return (.nfcVariantIcon, L10n.Nfc.tagRead)
        case .generic:
            return (.qrcodeIcon, L10n.Nfc.genericTagRead)
        }
    }

    private func showAlert(title: String, message: String) {
        presentOnTopmost(AppAlert(title: title, message: message, actions: [.init(title: L10n.okLabel)]))
    }

    private func handleMigration(url: URL) -> Bool {
        MainActor.assumeIsolated {
            let migration = AppMigrationCoordinator.shared
            guard migration.handle(url: url) else { return false }
            if migration.role == .previousApp, migration.handoffPhase != nil {
                coordinator?.dismissPresentedContent(completion: {})
            }
            return true
        }
    }

    private func showMy(for url: URL) -> Bool {
        // With the App Labs native pages on, the link is followed in them: there is no frontend
        // for the website to send the app back to.
        #if os(iOS)
        if isNativeHomeEnabled(), MyLink(url: url) != nil {
            openMyLinkNatively(url)
            return true
        }
        #endif

        return showMyInSafari(for: url)
    }

    @discardableResult
    private func showMyInSafari(for url: URL) -> Bool {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            Current.Log.info("couldn't create url components out of \(url)")
            return false
        }

        var queryItems = components.queryItems ?? []
        queryItems.append(.init(name: "mobile", value: "1"))
        components.queryItems = queryItems

        guard let updatedURL = components.url else {
            return false
        }

        #if os(macOS)
        // The Mac has no in-app browser: the page opens in the default one, and the link it redirects to
        // comes back to the app through its URL scheme.
        URLOpener.shared.open(updatedURL, options: [:], completionHandler: nil)
        #else
        // not animated in because it looks weird during the app launch animation
        coordinator?.present(SFSafariViewController(url: updatedURL), animated: false, completion: nil)
        #endif

        return true
    }
}

extension IncomingURLHandler {
    enum XCallbackError: FailureCallbackError {
        case generalError
        case eventNameMissing
        case serviceMissing
        case templateMissing

        var code: Int {
            switch self {
            case .generalError:
                return 0
            case .eventNameMissing:
                return 1
            case .serviceMissing:
                return 2
            case .templateMissing:
                return 2
            }
        }

        var message: String {
            switch self {
            case .generalError:
                return L10n.UrlHandler.XCallbackUrl.Error.general
            case .eventNameMissing:
                return L10n.UrlHandler.XCallbackUrl.Error.eventNameMissing
            case .serviceMissing:
                return L10n.UrlHandler.XCallbackUrl.Error.serviceMissing
            case .templateMissing:
                return L10n.UrlHandler.XCallbackUrl.Error.templateMissing
            }
        }
    }

    private func registerCallbackURLKitHandlers() {
        Manager.shared.callbackURLScheme = Manager.urlSchemes?.first

        Manager.shared["fire_event"] = { parameters, success, failure, cancel in
            guard let eventName = parameters["eventName"] else {
                failure(XCallbackError.eventNameMissing)
                return
            }

            var cleanParamters = parameters
            cleanParamters.removeValue(forKey: "eventName")
            let eventData = cleanParamters

            self.confirmAction(
                title: L10n.UrlHandler.FireEvent.Confirm.title,
                message: L10n.UrlHandler.FireEvent.Confirm.message(eventName),
                handler: {
                    firstly { () -> Promise<Void> in
                        if let api = Current.apis.first {
                            return api.CreateEvent(eventType: eventName, eventData: eventData)
                        } else {
                            throw XCallbackError.generalError
                        }
                    }.done {
                        success(nil)
                    }.catch { error in
                        Current.Log.error("Received error from createEvent during X-Callback-URL call: \(error)")
                        failure(XCallbackError.generalError)
                    }
                },
                cancelHandler: {
                    cancel()
                }
            )
        }

        Manager.shared["call_service"] = { parameters, success, failure, cancel in
            guard let service = parameters["service"] else {
                failure(XCallbackError.serviceMissing)
                return
            }

            let splitService = service.components(separatedBy: ".")
            let serviceDomain = splitService[0]
            let serviceName = splitService[1]

            var cleanParamters = parameters
            cleanParamters.removeValue(forKey: "service")
            let serviceData = cleanParamters

            self.confirmAction(
                title: L10n.UrlHandler.CallService.Confirm.title,
                message: L10n.UrlHandler.CallService.Confirm.message(service),
                handler: {
                    firstly { () -> Promise<Void> in
                        if let api = Current.apis.first {
                            return api.CallService(
                                domain: serviceDomain,
                                service: serviceName,
                                serviceData: serviceData,
                                triggerSource: .URLHandler
                            )
                        } else {
                            throw XCallbackError.generalError
                        }
                    }.done {
                        success(nil)
                    }.catch { error in
                        Current.Log.error("Received error from callService during X-Callback-URL call: \(error)")
                        failure(XCallbackError.generalError)
                    }
                },
                cancelHandler: {
                    cancel()
                }
            )
        }

        Manager.shared["send_location"] = { _, success, failure, cancel in
            self.confirmAction(
                title: L10n.UrlHandler.SendLocation.Confirm.title,
                message: L10n.UrlHandler.SendLocation.Confirm.message,
                handler: {
                    firstly {
                        Current.location.oneShotLocation(.XCallbackURL, nil)
                    }.then { location in
                        when(fulfilled: Current.apis.map { api in
                            api.SubmitLocation(updateType: .XCallbackURL, location: location, zone: nil)
                        })
                    }.done { _ in
                        success(nil)
                    }.catch { error in
                        Current.Log.error("Received error from getAndSendLocation during X-Callback-URL call: \(error)")
                        failure(XCallbackError.generalError)
                    }
                },
                cancelHandler: {
                    cancel()
                }
            )
        }

        Manager.shared["render_template"] = { parameters, success, failure, cancel in
            guard let template = parameters["template"] else {
                failure(XCallbackError.templateMissing)
                return
            }

            var cleanParamters = parameters
            cleanParamters.removeValue(forKey: "template")
            let variablesDict = cleanParamters

            self.confirmAction(
                title: L10n.UrlHandler.RenderTemplate.Confirm.title,
                message: L10n.UrlHandler.RenderTemplate.Confirm.message(template),
                handler: {
                    if let api = Current.apis.first {
                        api.connection.subscribe(
                            to: .renderTemplate(template, variables: variablesDict),
                            initiated: { result in
                                if case let .failure(error) = result {
                                    Current.Log
                                        .error(
                                            "Received error from RenderTemplate during X-Callback-URL call: \(error)"
                                        )
                                    failure(XCallbackError.generalError)
                                }
                            }, handler: { token, data in
                                token.cancel()
                                success(["rendered": String(describing: data.result)])
                            }
                        )
                    } else {
                        failure(XCallbackError.generalError)
                    }
                },
                cancelHandler: {
                    cancel()
                }
            )
        }
    }

    private func fireEventURLHandler(_ url: URL, _ serviceData: [String: String]) {
        // homeassistant://fire_event/custom_event?entity_id=device_tracker.entity

        firstly { () -> Promise<Void> in
            if let api = Current.apis.first {
                return api.CreateEvent(eventType: url.pathComponents[1], eventData: serviceData)
            } else {
                throw HomeAssistantAPI.APIError.notConfigured
            }
        }.done {
            self.showAlert(
                title: L10n.UrlHandler.FireEvent.Success.title,
                message: L10n.UrlHandler.FireEvent.Success.message(url.pathComponents[1])
            )
        }.catch { error in
            self.showAlert(
                title: L10n.errorLabel,
                message: L10n.UrlHandler.FireEvent.Error.message(
                    url.pathComponents[1],
                    error.localizedDescription
                )
            )
        }
    }

    private func callServiceURLHandler(
        _ callServiceTarget: (fullServiceName: String, domain: String, service: String),
        _ serviceData: [String: String]
    ) {
        // homeassistant://call_service/device_tracker.see?entity_id=device_tracker.entity
        firstly { () -> Promise<Void> in
            if let api = Current.apis.first {
                return api.CallService(
                    domain: callServiceTarget.domain,
                    service: callServiceTarget.service,
                    serviceData: serviceData,
                    triggerSource: .URLHandler
                )
            } else {
                throw HomeAssistantAPI.APIError.notConfigured
            }
        }.done { _ in
            self.showAlert(
                title: L10n.UrlHandler.CallService.Success.title,
                message: L10n.UrlHandler.CallService.Success.message(callServiceTarget.fullServiceName)
            )
        }.catch { error in
            self.showAlert(
                title: L10n.errorLabel,
                message: L10n.UrlHandler.CallService.Error.message(
                    callServiceTarget.fullServiceName,
                    error.localizedDescription
                )
            )
        }
    }

    private func callServiceTarget(from url: URL) -> (fullServiceName: String, domain: String, service: String)? {
        guard url.pathComponents.count > 1 else {
            Current.Log.error("not enough path components for call service handler")
            return nil
        }

        let fullServiceName = url.pathComponents[1]
        let components = fullServiceName.components(separatedBy: ".")

        guard components.count == 2, !components[0].isEmpty, !components[1].isEmpty else {
            Current.Log.error("invalid call service target in URL: \(LogRedaction.redactQuery(of: url))")
            return nil
        }

        return (fullServiceName, components[0], components[1])
    }

    private func sendLocationURLHandler() {
        // homeassistant://send_location/
        firstly {
            Current.location.oneShotLocation(.URLScheme, nil)
        }.then { location in
            when(fulfilled: Current.apis.map { api in
                api.SubmitLocation(updateType: .URLScheme, location: location, zone: nil)
            })
        }.done { _ in
            self.showAlert(
                title: L10n.UrlHandler.SendLocation.Success.title,
                message: L10n.UrlHandler.SendLocation.Success.message
            )
        }.catch { error in
            self.showAlert(
                title: L10n.errorLabel,
                message: L10n.UrlHandler.SendLocation.Error.message(error.localizedDescription)
            )
        }
    }
}
