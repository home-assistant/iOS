import Foundation
import PromiseKit
@preconcurrency import Shared
import SwiftUI

/// Handles the "Add To" functionality for Home Assistant entities, allowing users to add entities
/// to various iOS platform features and connected devices.
///
/// This class provides two main capabilities:
/// 1. Determining which actions are available for a given entity based on its type and domain
/// 2. Executing the selected action to add the entity to the chosen platform feature
final class EntityAddToHandler {
    /// What the screens an action opens are presented over: the web frontend, or the app's own pages.
    weak var webViewController: AppOverlayPresenter?

    init(webViewController: AppOverlayPresenter? = nil) {
        self.webViewController = webViewController
    }

    /// Returns the list of available actions for the specified entity.
    ///
    /// The available actions depend on the entity's domain and current system state.
    ///
    /// - Parameter entityId: The entity ID to get available actions for (e.g., "light.living_room")
    /// - Returns: Promise that resolves to a list of actions that can be performed for this entity
    func actionsForEntity(entityId: String) -> Promise<[any EntityAddToAction]> {
        Promise { seal in
            DispatchQueue.global(qos: .userInitiated).async {
                var actions: [any EntityAddToAction] = []

                // Extract the domain from the entity ID
                let domain = Domain(entityId: entityId)

                // CarPlay is available on iPhone only (not iPad) for supported domains
                #if !(targetEnvironment(macCatalyst) || os(macOS))
                if !Current.isMac, UIDevice.current.userInterfaceIdiom == .phone {
                    let isCarPlaySupported = domain.map { Domain.carPlaySupported.contains($0) } ?? false
                    if isCarPlaySupported {
                        actions.append(CarPlayQuickAccessAction())
                    }
                }
                #endif

                // Watch is available on iPhone for supported domains
                #if os(iOS)
                if !Current.isMac {
                    let isWatchSupported = domain.map { Domain.watchAddable.contains($0) } ?? false
                    if isWatchSupported {
                        actions.append(WatchItemAction())
                    }
                    // The complication builder renders any entity's state, so no domain check here;
                    // only a phone pairs with a watch, so an iPad is never offered one.
                    if UIDevice.current.userInterfaceIdiom == .phone {
                        actions.append(WatchComplicationAction())
                    }
                }
                #endif

                // Widgets are available on all platforms
                actions.append(CustomWidgetAction())

                // Mac titlebar/toolbar is available on Mac Catalyst for any entity
                if Current.isMac, domain != nil {
                    actions.append(MacToolbarItemAction())
                }

                if domain != nil {
                    actions.append(DeeplinkAction())

                    // Writing the deep link onto a tag needs NFC hardware, which Catalyst and the
                    // older devices never have.
                    if Current.tags.isNFCAvailable {
                        actions.append(NFCTagAction())
                    }
                }

                seal.fulfill(actions)
            }
        }
    }

    /// Executes the specified action to add the entity to the chosen platform feature.
    ///
    /// This function performs the appropriate operation based on the action type.
    ///
    /// - Parameters:
    ///   - action: The action to execute
    ///   - entityId: The entity ID to add (e.g., "light.living_room")
    /// - Returns: Promise that resolves when the action is executed
    func execute(action: any EntityAddToAction, entityId: String) -> Promise<Void> {
        Promise { seal in
            DispatchQueue.main.async { [weak self] in
                guard let self else {
                    seal.reject(EntityAddToError.handlerDeallocated)
                    return
                }

                guard let webViewController else {
                    seal.reject(EntityAddToError.webViewControllerUnavailable)
                    return
                }

                let actionType = EntityAddToActionType(rawValue: action.actionType)

                switch actionType {
                case .carPlayQuickAccess:
                    addToCarPlayQuickAccess(entityId: entityId, webViewController: webViewController)
                    seal.fulfill(())

                case .watchItem:
                    addToWatchItems(entityId: entityId, webViewController: webViewController)
                    seal.fulfill(())

                case .watchComplication:
                    openComplicationBuilder(entityId: entityId, webViewController: webViewController)
                    seal.fulfill(())

                case .customWidget:
                    openWidgetBuilder(
                        actionType: actionType,
                        entityId: entityId,
                        webViewController: webViewController
                    )
                    seal.fulfill(())

                case .macToolbarItem:
                    addToMacToolbar(entityId: entityId, webViewController: webViewController)
                    seal.fulfill(())

                case .deeplink:
                    openDeeplink(entityId: entityId, webViewController: webViewController)
                    seal.fulfill(())

                case .nfcTag:
                    writeDeeplinkToNFCTag(entityId: entityId).done {
                        seal.fulfill(())
                    }.catch { error in
                        seal.reject(error)
                    }

                case .none:
                    seal.reject(EntityAddToError.unknownActionType)
                }
            }
        }
    }

    // MARK: - Private Methods

    private func addToCarPlayQuickAccess(entityId: String, webViewController: AppOverlayPresenter) {
        // Navigate to CarPlay configuration screen
        Current.Log.info("Adding entity \(entityId) to CarPlay quick access")
        let viewModel = CarPlayConfigurationViewModel(prefilledItem: .init(
            id: entityId,
            serverId: webViewController.server.identifier.rawValue,
            type: .entity
        ))
        let carPlaySettingsView = CarPlayConfigurationView(needsNavigationStack: true, viewModel: viewModel)
        webViewController.presentOverlayController(
            controller: carPlaySettingsView.embeddedInHostingController(),
            animated: true
        )
    }

    private func addToWatchItems(entityId: String, webViewController: AppOverlayPresenter) {
        // Navigate to Watch configuration screen
        Current.Log.info("Adding entity \(entityId) to Watch")
        let viewModel = WatchConfigurationViewModel(prefilledItem: .init(
            id: entityId,
            serverId: webViewController.server.identifier.rawValue,
            type: .entity
        ))
        let watchSettingsView = WatchConfigurationView(needsNavigationStack: true, viewModel: viewModel)
        webViewController.presentOverlayController(
            controller: watchSettingsView.embeddedInHostingController(),
            animated: true
        )
    }

    /// Opens the complication builder as a new complication with the entity already picked, the same
    /// screen the Apple Watch settings open from "New complication", minus the source and entity steps.
    private func openComplicationBuilder(entityId: String, webViewController: AppOverlayPresenter) {
        Current.Log.info("Opening complication builder for entity \(entityId)")
        // No watch pairs with a Mac, which does not offer this either.
        #if os(iOS)
        let editor = WatchComplicationBuilderEditView(
            prefilledEntityId: entityId,
            serverId: webViewController.server.identifier.rawValue
        )
        let builder = NavigationView { editor }.navigationViewStyle(.stack)
        webViewController.presentOverlayController(
            controller: builder.embeddedInHostingController(),
            animated: true
        )
        #endif
    }

    private func addToMacToolbar(entityId: String, webViewController: AppOverlayPresenter) {
        Current.Log.info("Adding entity \(entityId) to Mac toolbar")
        let serverId = webViewController.server.identifier.rawValue

        do {
            var config = try MacToolbarConfig.config() ?? MacToolbarConfig()

            let addedItem: MagicItem
            if let existing = config.items.first(where: { $0.id == entityId && $0.serverId == serverId }) {
                addedItem = existing
            } else {
                let appEntity = HAAppEntity.entity(id: entityId, serverId: serverId)
                let iconName = appEntity?.icon
                    ?? Domain(rawValue: appEntity?.domain ?? "")?.icon(deviceClass: appEntity?.rawDeviceClass).name
                    ?? MaterialDesignIcons.dotsGridIcon.name

                let item = MagicItem(
                    id: entityId,
                    serverId: serverId,
                    type: .entity,
                    customization: .init(icon: iconName),
                    action: .moreInfoDialog,
                    displayText: appEntity?.name
                )
                config.items.append(item)
                addedItem = item

                try Current.database().write { db in
                    try config.insert(db, onConflict: .replace)
                }
            }

            NotificationCenter.default.post(
                name: .macToolbarConfigDidChange,
                object: nil,
                userInfo: [MacToolbarConfigChange.userInfoKey: MacToolbarConfigChange.added(addedItem)]
            )
        } catch {
            Current.Log.error("Failed to add entity \(entityId) to Mac toolbar: \(error.localizedDescription)")
        }
    }

    private func openDeeplink(entityId: String, webViewController: AppOverlayPresenter) {
        DeeplinkPresenter.present(target: .entity(id: entityId), from: webViewController)
    }

    /// Writes the same deep link the `DeeplinkAction` hands out onto an NFC tag, so that scanning the
    /// tag opens the entity's more info dialog. The system NFC sheet is the whole UI here: it asks for
    /// the tag, reports success, and shows any write failure.
    private func writeDeeplinkToNFCTag(entityId: String) -> Promise<Void> {
        guard let deeplink = DeeplinkTarget.entity(id: entityId).url(serverName: nil) else {
            Current.Log.error("Could not build a deeplink for entity \(entityId) to write to an NFC tag")
            return .init(error: EntityAddToError.invalidPayload)
        }

        Current.Log.info("Writing deeplink for entity \(entityId) to an NFC tag")
        return Current.tags.writeNFC(
            deeplink: deeplink,
            alertMessage: L10n.Nfc.Write.Deeplink.startMessage(Current.device.inspecificModel())
        )
    }

    private func openWidgetBuilder(
        actionType: EntityAddToActionType?,
        entityId: String,
        webViewController: AppOverlayPresenter
    ) {
        Current.Log.info("Opening widget selection for entity \(entityId)")

        let serverId = webViewController.server.identifier.rawValue

        let selectionView = WidgetSelectionView(
            entityId: entityId,
            serverId: serverId
        ) { [weak self] selectedWidget in
            self?.handleWidgetSelection(
                widget: selectedWidget,
                entityId: entityId,
                serverId: serverId,
                webViewController: webViewController
            )
        }
        .modify { view in
            if Current.isMac {
                view.toolbar(content: {
                    ToolbarItem(placement: .topBarLeading) {
                        CloseButton {
                            webViewController.dismissOverlayController(animated: true, completion: nil)
                        }
                    }
                })
            } else {
                view
            }
        }

        let hostingController = selectionView.embeddedInHostingController()

        #if os(macOS)
        webViewController.presentOverlayController(controller: hostingController, animated: true)
        #else
        if Current.isMac {
            let navigationController = UINavigationController(rootViewController: hostingController)
            webViewController.presentOverlayController(controller: navigationController, animated: true)
        } else {
            // Present as a bottom sheet
            if let sheet = hostingController.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
                sheet.prefersScrollingExpandsWhenScrolledToEdge = false
            }
            webViewController.presentOverlayController(controller: hostingController, animated: true)
        }
        #endif
    }

    private func handleWidgetSelection(
        widget: CustomWidget?,
        entityId: String,
        serverId: String,
        webViewController: AppOverlayPresenter
    ) {
        // Small delay to allow the selection sheet to dismiss
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if let widget {
                // Add entity to existing widget
                self.addEntityToWidget(
                    widget: widget,
                    entityId: entityId,
                    serverId: serverId,
                    webViewController: webViewController
                )
            } else {
                // Create new widget with the entity pre-filled
                self.createNewWidgetWithEntity(
                    entityId: entityId,
                    serverId: serverId,
                    webViewController: webViewController
                )
            }
        }
    }

    private func addEntityToWidget(
        widget: CustomWidget,
        entityId: String,
        serverId: String,
        webViewController: AppOverlayPresenter
    ) {
        Current.Log.info("Adding entity \(entityId) to widget '\(widget.name)'")

        // Create a new MagicItem for the entity
        let newItem = MagicItem(
            id: entityId,
            serverId: serverId,
            type: .entity
        )

        // Create updated widget with the new item
        var updatedWidget = widget
        updatedWidget.items.append(newItem)

        // Save to database
        do {
            try Current.database().write { db in
                try updatedWidget.update(db)
            }

            // Open the widget creation view to let user see and further customize
            let widgetCreationView = WidgetCreationView(needsNavigationStack: true, widget: updatedWidget) {
                // Reload widgets after changes
            }
            let hostingController = widgetCreationView
                .embeddedInHostingController()

            webViewController.presentOverlayController(controller: hostingController, animated: true)
        } catch {
            Current.Log.error("Failed to add entity to widget: \(error.localizedDescription)")
        }
    }

    private func createNewWidgetWithEntity(
        entityId: String,
        serverId: String,
        webViewController: AppOverlayPresenter
    ) {
        Current.Log.info("Creating new widget with entity \(entityId)")

        // Create a new widget with the entity pre-filled
        let newItem = MagicItem(
            id: entityId,
            serverId: serverId,
            type: .entity
        )

        let newWidget = CustomWidget(
            id: UUID().uuidString,
            name: "",
            items: [newItem]
        )

        let widgetCreationView = WidgetCreationView(needsNavigationStack: true, widget: newWidget) {
            // Reload widgets after changes
        }

        let hostingController = widgetCreationView
            .embeddedInHostingController()

        webViewController.presentOverlayController(controller: hostingController, animated: true)
    }
}

// MARK: - Error Types

extension EntityAddToError {
    static let handlerDeallocated = EntityAddToError.decodingFailed
    static let webViewControllerUnavailable = EntityAddToError.decodingFailed
    static let unknownActionType = EntityAddToError.invalidPayload
}
