import SFSafeSymbols
import SwiftUI

/// A view modifier that conditionally disables the primary action button in BaseOnboardingView
public struct DisabledPrimaryActionModifier: ViewModifier {
    let isDisabled: Bool

    public func body(content: Content) -> some View {
        content
            .environment(\.disableOnboardingPrimaryAction, isDisabled)
    }
}

/// Environment key for disabling the primary action button
private struct DisableOnboardingPrimaryActionKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

private struct OnboardingVerticalBarPrimarySymbolKey: EnvironmentKey {
    static let defaultValue: SFSymbol? = nil
}

private struct OnboardingAssumesVerticalBarKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var disableOnboardingPrimaryAction: Bool {
        get { self[DisableOnboardingPrimaryActionKey.self] }
        set { self[DisableOnboardingPrimaryActionKey.self] = newValue }
    }

    var onboardingVerticalBarPrimarySymbol: SFSymbol? {
        get { self[OnboardingVerticalBarPrimarySymbolKey.self] }
        set { self[OnboardingVerticalBarPrimarySymbolKey.self] = newValue }
    }

    var onboardingAssumesVerticalBar: Bool {
        get { self[OnboardingAssumesVerticalBarKey.self] }
        set { self[OnboardingAssumesVerticalBarKey.self] = newValue }
    }
}

public extension View {
    /// Conditionally disables the primary action button in BaseOnboardingView
    /// - Parameter isDisabled: When true, the primary button will be disabled
    /// - Returns: A view with the primary action disabled state modifier applied
    func disableOnboardingPrimaryAction(_ isDisabled: Bool) -> some View {
        modifier(DisabledPrimaryActionModifier(isDisabled: isDisabled))
    }

    func onboardingActionsInVerticalBar(primarySymbol: SFSymbol = .chevronForward) -> some View {
        environment(\.onboardingVerticalBarPrimarySymbol, primarySymbol)
    }
}
