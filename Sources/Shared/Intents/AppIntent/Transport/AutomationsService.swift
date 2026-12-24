import Foundation

/// The actions the automation, script and scene editors perform themselves, each as
/// `<domain>.<service>`: an automation is run and turned on or off, a scene is activated or its
/// states applied. A script is run by its own name (`script.<object id>`), which is no fixed word:
/// ``scriptDomain`` is its domain.
///
/// These, and a script by its name, are the only actions ``AutomationsAppIntent`` performs.
public enum AutomationsService: String, CaseIterable, Sendable {
    case triggerAutomation = "automation.trigger"
    case turnOnAutomation = "automation.turn_on"
    case turnOffAutomation = "automation.turn_off"
    case activateScene = "scene.turn_on"
    case applyScene = "scene.apply"

    /// The domain whose actions are the scripts themselves.
    public static let scriptDomain = "script"

    /// Whether the editors perform an action of a domain: one of the cases, or a script by its
    /// object id (lowercase letters, digits and `_`).
    public static func allows(domain: String, service: String) -> Bool {
        if domain == scriptDomain {
            return !service.isEmpty && service.allSatisfy(isObjectIdCharacter)
        }
        return AutomationsService(rawValue: "\(domain).\(service)") != nil
    }

    private static func isObjectIdCharacter(_ character: Character) -> Bool {
        character.isASCII && (character.isLowercase || character.isNumber || character == "_")
    }
}
