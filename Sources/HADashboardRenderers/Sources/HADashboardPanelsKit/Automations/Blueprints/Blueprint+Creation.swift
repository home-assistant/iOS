import HADashboardUIKit

extension Blueprint {
    /// The editor of a new automation or script.
    var newItemRoute: AutomationsRoute {
        domain == .script ? .scriptEditor(id: nil) : .automationEditor(id: nil)
    }

    /// What an automation or a script made from the blueprint starts with.
    var newItemConfig: HADashboardValue {
        ["use_blueprint": ["path": .string(path)]]
    }
}
