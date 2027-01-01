import Foundation
import HADashboardUIKit

/// Reads what the server calls the actions, and the triggers and conditions of the integrations a
/// configuration uses, into the context every automation, script and trace page describes its
/// steps from. The frontend reads the same with `loadBackendTranslation("services")`,
/// `("triggers")` and `("conditions")`; each is asked for once.
@MainActor
enum DashboardAutomationWordsLoader {
    /// - Parameter config: the configuration whose integrations' triggers and conditions are to
    ///   be named, when there is one.
    static func load(from host: some DashboardPanelsHost, config: HADashboardValue? = nil) async {
        let context = host.context
        if !context.automationWords.hasActions, case let .success(services) = await host.system(.actions) {
            let domains = AutomationServerWords.actionDomains(in: services)
            var translations: HADashboardValue?
            if !domains.isEmpty, case let .success(answer) = await host.dataEntryFlow(
                .translations(category: .services, integrations: domains)
            ) {
                translations = answer
            }
            var words = context.automationWords
            words.addActions(services: services, translations: translations)
            context.automationWords = words
        }
        await loadManifestsAndIcons(from: host)
        let missing = config.map(AutomationServerWords.platformDomains(in:))?
            .filter { !context.automationWords.platformDomains.contains($0) } ?? []
        guard !missing.isEmpty else {
            return
        }
        var words = context.automationWords
        for category in [FrontendTranslationCategory.triggers, .conditions] {
            if case let .success(answer) = await host.dataEntryFlow(
                .translations(category: category, integrations: missing)
            ) {
                words.addPlatforms(domains: missing, translations: answer)
            }
        }
        context.automationWords = words
    }

    /// Which integrations' names a row leaves out, and the icons rows lead with. A row does without
    /// them until they are there, and on a host that cannot ask.
    private static func loadManifestsAndIcons(from host: some DashboardPanelsHost) async {
        guard let pagesHost = host as? any DashboardSystemPagesHost else {
            return
        }
        let context = host.context
        if context.automationWords.entityDomains == nil,
           case let .success(manifests) = await pagesHost.systemPages(.integrationManifests) {
            context.automationWords.addManifests(manifests)
        }
        for category in AutomationIconCategory.allCases where context.automationWords.icons[category] == nil {
            if case let .success(answer) = await pagesHost.systemPages(.automationIcons(category)) {
                context.automationWords.addIcons(category, answer: answer)
            }
        }
    }
}
