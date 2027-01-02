#if canImport(CarPlay)
import CarPlay
import Foundation
import HAKit
import Shared

final class CarPlayServersListTemplate: CarPlayTemplateProvider {
    private let viewModel: CarPlayServerListViewModel
    private let assistSettingsTemplate = CarPlayAssistSettingsTemplate()
    private weak var tabsSelectionTemplate: CPListTemplate?
    private weak var layoutSelectionTemplate: CPListTemplate?
    private weak var serverSelectionTemplate: CPListTemplate?

    var template: CPListTemplate
    weak var sceneDelegate: CarPlaySceneDelegate?
    weak var interfaceController: CPInterfaceController? {
        didSet {
            viewModel.interfaceController = interfaceController
        }
    }

    /// Set only by tests, which cannot construct a `CPInterfaceController`.
    var navigatorOverride: CarPlayNavigationPresenting?
    private var navigator: CarPlayNavigationPresenting? {
        navigatorOverride ?? interfaceController
    }

    init(viewModel: CarPlayServerListViewModel) {
        self.viewModel = viewModel
        self.template = CPListTemplate(title: L10n.CarPlay.Navigation.Tab.settings, sections: [])
        template.tabTitle = L10n.CarPlay.Labels.Tab.settings
        template.tabImage = MaterialDesignIcons.cogIcon.carPlayIcon()

        viewModel.templateProvider = self
    }

    func templateWillDisappear(template: CPTemplate) {
        if template == tabsSelectionTemplate {
            viewModel.commitTabSelection()
            tabsSelectionTemplate = nil
        }

        if template == layoutSelectionTemplate {
            viewModel.commitLayoutSelection()
            layoutSelectionTemplate = nil
        }

        if template == serverSelectionTemplate {
            viewModel.commitServerSelection()
            serverSelectionTemplate = nil
        }

        if template == self.template {
            viewModel.removeServerObserver()
        }
    }

    func templateWillAppear(template: CPTemplate) {
        if template == self.template {
            viewModel.addServerObserver()
            update()
        }
    }

    func entitiesStateChange(serverId: String, entities: HACachedStates) {
        /* no-op */
    }

    @objc func update() {
        template.updateSections([
            CPListSection(items: [
                mainServerItem,
                layoutItem,
                tabsItem,
                showAddEditButtonsItem,
                assistSettingsItem,
                troubleshootingItem,
            ]),
        ])
    }

    func showNoServerAlert() {
        guard navigator?.presentedTemplate == nil else {
            return
        }

        let alertTemplate = CarPlayNoServerAlert()
        alertTemplate.interfaceController = navigator
        alertTemplate.present()
    }

    private var mainServerItem: CPListItem {
        let item = CPListItem(
            text: L10n.CarPlay.Labels.Settings.MainServer.title,
            detailText: CarPlayPreferredServer.current?.info.name
        )
        item.accessoryType = .disclosureIndicator
        item.handler = { [weak self] _, completion in
            self?.presentServerSelection()
            completion()
        }
        return item
    }

    private var layoutItem: CPListItem {
        let item = CPListItem(
            text: L10n.Carplay.Tab.QuickAccess.layout,
            detailText: viewModel.quickAccessLayout.name
        )
        item.accessoryType = .disclosureIndicator
        item.handler = { [weak self] _, completion in
            self?.presentLayoutSelection()
            completion()
        }
        return item
    }

    private var tabsItem: CPListItem {
        let item = CPListItem(
            text: L10n.CarPlay.Config.Tabs.title,
            detailText: viewModel.tabsSummary
        )
        item.accessoryType = .disclosureIndicator
        item.handler = { [weak self] _, completion in
            self?.presentTabsSelection()
            completion()
        }
        return item
    }

    private var showAddEditButtonsItem: CPListItem {
        let item = CPListItem(
            text: L10n.CarPlay.Config.QuickAccess.ShowAddEditButtons.title,
            detailText: nil,
            image: viewModel.showAddEditButtons ? MaterialDesignIcons.checkIcon.carPlayIcon() : nil
        )
        item.accessoryType = .none
        item.handler = { [weak self] _, completion in
            self?.viewModel.toggleShowAddEditButtons()
            completion()
        }
        return item
    }

    private var assistSettingsItem: CPListItem {
        let item = CPListItem(
            text: L10n.Assist.Settings.title,
            detailText: nil
        )
        item.accessoryType = .disclosureIndicator
        item.handler = { [weak self] _, completion in
            self?.assistSettingsTemplate.present(using: self?.navigator)
            completion()
        }
        return item
    }

    private var troubleshootingItem: CPListItem {
        let item = CPListItem(
            text: L10n.CarPlay.Labels.Settings.Troubleshooting.title,
            detailText: nil
        )
        item.accessoryType = .disclosureIndicator
        item.handler = { [weak self] _, completion in
            self?.presentTroubleshooting()
            completion()
        }
        return item
    }

    private func serverItem(server: Server, template: CPListTemplate) -> CPListItem {
        let serverItem = CPListItem(
            text: server.info.name,
            detailText: nil,
            image: viewModel.isServerActive(server) ? MaterialDesignIcons.checkIcon.carPlayIcon() : nil
        )
        serverItem.handler = { [weak self, weak template] _, completion in
            guard let self, let template else {
                completion()
                return
            }

            viewModel.setServer(server)
            Task { @MainActor [weak self] in
                guard let self else {
                    completion()
                    return
                }
                await template.updateSections([serverSelectionSection(template: template)])
                completion()
            }
        }
        serverItem.accessoryType = .none
        return serverItem
    }

    private func presentServerSelection() {
        let selectionTemplate = CPListTemplate(title: L10n.CarPlay.Labels.Settings.MainServer.title, sections: [])
        if navigator?.pushTemplateWithinDepthLimit(selectionTemplate, animated: true, completion: nil) != false {
            viewModel.beginServerSelection()
            serverSelectionTemplate = selectionTemplate
            Task { @MainActor [weak self] in
                guard let self else { return }
                await selectionTemplate.updateSections([serverSelectionSection(template: selectionTemplate)])
            }
        }
    }

    private func serverSelectionSection(template: CPListTemplate) async -> CPListSection {
        var servers = [CPListItem]()
        for server in Current.servers.all {
            guard await server.activeURL() != nil else { continue }
            servers.append(serverItem(server: server, template: template))
        }

        guard !servers.isEmpty else {
            return CPListSection(items: [
                CPListItem(text: L10n.CarPlay.Labels.noServersAvailable, detailText: nil),
            ])
        }

        return CPListSection(items: servers, header: L10n.CarPlay.Labels.selectServer, sectionIndexTitle: nil)
    }

    private func presentLayoutSelection() {
        let selectionTemplate = CPListTemplate(title: L10n.Carplay.Tab.QuickAccess.layout, sections: [])
        if navigator?.pushTemplateWithinDepthLimit(selectionTemplate, animated: true, completion: nil) != false {
            viewModel.beginLayoutSelection()
            layoutSelectionTemplate = selectionTemplate
            selectionTemplate.updateSections([layoutSelectionSection(template: selectionTemplate)])
        }
    }

    private func layoutSelectionSection(template: CPListTemplate) -> CPListSection {
        CPListSection(items: CarPlayQuickAccessLayout.allCases.map { layoutItem(layout: $0, template: template) })
    }

    private func layoutItem(layout: CarPlayQuickAccessLayout, template: CPListTemplate) -> CPListItem {
        let item = CPListItem(
            text: layout.name,
            detailText: nil,
            image: viewModel.isLayoutActive(layout) ? MaterialDesignIcons.checkIcon.carPlayIcon() : nil
        )
        item.accessoryType = .none
        item.handler = { [weak self, weak template] _, completion in
            guard let self, let template else {
                completion()
                return
            }

            viewModel.setLayout(layout)
            template.updateSections([layoutSelectionSection(template: template)])
            completion()
        }
        return item
    }

    private func presentTabsSelection() {
        let selectionTemplate = CPListTemplate(title: L10n.CarPlay.Config.Tabs.title, sections: [])
        if navigator?.pushTemplateWithinDepthLimit(selectionTemplate, animated: true, completion: nil) != false {
            viewModel.beginTabSelection()
            tabsSelectionTemplate = selectionTemplate
            selectionTemplate.updateSections([tabsSelectionSection(template: selectionTemplate)])
        }
    }

    private func tabsSelectionSection(template: CPListTemplate) -> CPListSection {
        // Fetch the folders once and resolve tab names in-memory instead of per row.
        let folders = viewModel.tabFolderItems
        return CPListSection(items: viewModel.selectableTabs.map { tab in
            tabItem(tab: tab, name: tab.name(folders: folders), template: template)
        })
    }

    private func tabItem(tab: CarPlayTab, name: String, template: CPListTemplate) -> CPListItem {
        let item = CPListItem(
            text: name,
            detailText: nil,
            image: viewModel.isTabActive(tab) ? MaterialDesignIcons.checkIcon.carPlayIcon() : nil
        )
        item.accessoryType = .none
        item.handler = { [weak self, weak template] _, completion in
            guard let self, let template else {
                completion()
                return
            }

            if tab != .settings {
                viewModel.setTab(tab, active: !viewModel.isTabActive(tab))
                template.updateSections([tabsSelectionSection(template: template)])
            }
            completion()
        }
        return item
    }

    private func presentTroubleshooting() {
        let troubleshootingTemplate = CPListTemplate(
            title: L10n.CarPlay.Labels.Settings.Troubleshooting.title,
            sections: [
                CPListSection(items: [
                    assistAudioItem,
                    forceCloseItem,
                ]),
            ]
        )
        navigator?.pushTemplateWithinDepthLimit(troubleshootingTemplate, animated: true, completion: nil)
    }

    private var assistAudioItem: CPListItem {
        let item = CPListItem(
            text: L10n.CarPlay.Labels.Settings.Troubleshooting.AssistAudio.title,
            detailText: viewModel.ttsPlaybackStrategy.title
        )
        item.accessoryType = .disclosureIndicator
        item.handler = { [weak self] _, completion in
            self?.presentAssistAudioSelection()
            completion()
        }
        return item
    }

    private func presentAssistAudioSelection() {
        let selectionTemplate = CPListTemplate(
            title: L10n.CarPlay.Labels.Settings.Troubleshooting.AssistAudio.title,
            sections: [
                CPListSection(items: CarPlayAssistTTSPlaybackStrategy.allCases.map {
                    ttsPlaybackStrategyItem(strategy: $0)
                }),
            ]
        )
        navigator?.pushTemplateWithinDepthLimit(selectionTemplate, animated: true, completion: nil)
    }

    private func ttsPlaybackStrategyItem(strategy: CarPlayAssistTTSPlaybackStrategy) -> CPListItem {
        let item = CPListItem(
            text: strategy.title,
            detailText: nil,
            image: viewModel.ttsPlaybackStrategy == strategy ? MaterialDesignIcons.checkIcon.carPlayIcon() : nil
        )
        item.accessoryType = .none
        item.handler = { [weak self] _, completion in
            self?.viewModel.setTTSPlaybackStrategy(strategy)
            self?.navigator?.popTemplate(animated: true, completion: CarPlayCompletion.logFailure)
            completion()
        }
        return item
    }

    private var forceCloseItem: CPListItem {
        let item = CPListItem(
            text: L10n.CarPlay.Labels.Settings.Troubleshooting.ForceClose.title,
            detailText: nil
        )
        item.handler = { _, _ in
            // A plain exit: the point is a restart, and trapping here filed a crash report per use
            // that ranked above the app's real crashes.
            exit(0)
        }
        return item
    }
}
#endif
