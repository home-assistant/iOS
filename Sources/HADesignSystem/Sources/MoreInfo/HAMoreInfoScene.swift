#if !os(watchOS)
import HAIconic
import SwiftUI

/// A scene's more-info dialog: the scene's row with an "Activate" button, or its state while it is
/// unavailable. The SwiftUI counterpart of what the frontend shows for a scene: `state-card-scene`,
/// since the domain has no more-info control of its own.
public struct HAMoreInfoScene: View {
    private let name: String
    private let icon: MaterialDesignIcons
    private let color: Color
    private let lastChanged: Date
    private let now: Date
    private let unavailableState: String?
    private let actionLabel: String
    private let usesControlButton: Bool
    private let onActivate: () -> Void

    /// - Parameters:
    ///   - unavailableState: The state to show instead of the button ("Unavailable"), or `nil`
    ///     while the scene can be activated.
    ///   - actionLabel: What the button says, for the siblings of a scene the frontend draws the
    ///     same way: a script is run and a button is pressed.
    ///   - usesControlButton: Draws the action as a filled control button, as `state-card-button`
    ///     does for a button entity, where a scene and a script have a plain text button.
    public init(
        name: String,
        icon: MaterialDesignIcons = .paletteIcon,
        color: Color = .haPrimary,
        lastChanged: Date,
        now: Date,
        unavailableState: String? = nil,
        actionLabel: String = HADesignSystemEnvironment.current.strings.sceneActivate,
        usesControlButton: Bool = false,
        onActivate: @escaping () -> Void
    ) {
        self.name = name
        self.icon = icon
        self.color = color
        self.lastChanged = lastChanged
        self.now = now
        self.unavailableState = unavailableState
        self.actionLabel = actionLabel
        self.usesControlButton = usesControlButton
        self.onActivate = onActivate
    }

    public var body: some View {
        HAMoreInfoStateCard(
            name: name,
            icon: icon,
            color: unavailableState == nil ? color : .haDisabled,
            lastChanged: lastChanged,
            now: now
        ) {
            if usesControlButton {
                // `min-width: 40px` and `--control-button-padding: 0 var(--ha-space-4)`.
                HAControlButton(title: actionLabel, isDisabled: unavailableState != nil, action: onActivate)
                    .frame(height: 40)
                    .fixedSize(horizontal: true, vertical: false)
            } else if let unavailableState {
                Text(unavailableState)
            } else {
                // `ha-button` in its plain appearance, small.
                Button(actionLabel, action: onActivate)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.haPrimary)
            }
        }
    }
}

#Preview {
    VStack {
        HAMoreInfoScene(name: "Romantic scene", lastChanged: Date(timeIntervalSinceNow: -600), now: Date()) {}
        HAMoreInfoScene(
            name: "Romantic scene",
            lastChanged: Date(timeIntervalSinceNow: -2400),
            now: Date(),
            unavailableState: "Unavailable"
        ) {}
    }
    .padding()
}

extension HAMoreInfoScene: FrontendComponent {
    public static var frontendComponentName: String { "state-card-scene" }
    public static var frontendComponentVersion: String { "2026-10-12" }
}

#endif
