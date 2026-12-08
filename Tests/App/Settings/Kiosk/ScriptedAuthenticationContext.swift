import Foundation
import LocalAuthentication

/// Answers authentication requests by itself, as the test says, and counts them, so nothing ever
/// puts the system's passcode prompt on screen.
final class ScriptedAuthenticationContext: LAContext {
    var canAuthenticate = true
    var succeeds = true
    private(set) var evaluations = 0

    override func canEvaluatePolicy(_ policy: LAPolicy, error: NSErrorPointer) -> Bool {
        if !canAuthenticate {
            error?.pointee = NSError(domain: LAErrorDomain, code: LAError.passcodeNotSet.rawValue)
        }
        return canAuthenticate
    }

    override func evaluatePolicy(
        _ policy: LAPolicy,
        localizedReason: String,
        reply: @escaping (Bool, (any Error)?) -> Void
    ) {
        evaluations += 1
        reply(succeeds, succeeds ? nil : NSError(domain: LAErrorDomain, code: LAError.userCancel.rawValue))
    }
}
