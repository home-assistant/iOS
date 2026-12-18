import HAKit

/// The `button` feature: one button that presses a button, activates a scene or runs a script,
/// with the variables the feature gives. The frontend's `hui-button-card-feature`.
public enum ButtonFeature {
    /// The domains whose entities the feature works for.
    public static let domains: [Domain] = [.button, .inputButton, .scene, .script]

    public static func supports(_ entity: HAEntity) -> Bool {
        domains.map(\.rawValue).contains(entity.domain)
    }

    /// A button is pressed; a scene or a script is turned on.
    public static func service(for domain: Domain) -> Service {
        domain == .button || domain == .inputButton ? .press : .turnOn
    }

    /// What the action is sent with, besides the entity: the feature's `data`, as the variables.
    public static func data(_ data: HADashboardValue?) -> [String: HADashboardValue] {
        guard let data, data != .null else {
            return [:]
        }
        return ["variables": data]
    }

    public static func isDisabled(_ entity: HAEntity) -> Bool {
        entity.state == Domain.State.unavailable.rawValue
    }

    /// What the button says: the feature's `action_name`, or "Press".
    public static func label(actionName: String?, strings: DashboardStrings) -> String {
        actionName ?? strings.press
    }

    /// Whether a script asks for a value the feature does not give, so its details are opened to
    /// ask for it rather than running it: `hasRequiredScriptFields` and not
    /// `requiredScriptFieldsFilled`.
    ///
    /// - Parameter configuration: the script as written, whose `fields` say what it asks for.
    public static func needsFields(configuration: HADashboardValue?, data: HADashboardValue?) -> Bool {
        guard let fields = configuration?["fields"]?.objectValue, !fields.isEmpty else {
            return false
        }
        let required = fields.filter { $0.value["required"]?.boolValue == true }.map(\.key)
        guard !required.isEmpty else {
            return false
        }
        guard let given = data?.objectValue else {
            return true
        }
        // A key given as `null` counts: the frontend only checks it is not `undefined`.
        return required.contains { !given.keys.contains($0) }
    }
}
