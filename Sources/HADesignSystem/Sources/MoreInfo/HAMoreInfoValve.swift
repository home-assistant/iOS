#if !os(watchOS)
import HAIconic
import SwiftUI

/// A valve's more-info dialog: its position slider, or its open/stop/close buttons, with a switch
/// between the two when it has both, and its favourite positions. The SwiftUI counterpart of the
/// frontend's `more-info-valve`.
public struct HAMoreInfoValve: View {
    private let state: String
    private let lastChanged: Date
    private let now: Date
    private let color: Color
    private let position: Binding<Double>?
    private let buttons: HAStateControlCoverButtons?
    private let toggle: Binding<Bool>?
    private let favorites: [HAMoreInfoFavoritePosition]
    private let isUnavailable: Bool
    @State private var showsButtons = false

    /// - Parameters:
    ///   - state: The header, "Open · 50%".
    ///   - position: 0 closed to 100 open, when the valve can be set to a position.
    ///   - buttons: The valve's commands, when it has any.
    ///   - toggle: Open (`true`) or closed, for a valve that only opens and closes; it then shows a
    ///     switch instead of buttons.
    ///   - favorites: The positions offered as shortcuts.
    public init(
        state: String,
        lastChanged: Date,
        now: Date,
        color: Color,
        position: Binding<Double>? = nil,
        buttons: HAStateControlCoverButtons? = nil,
        toggle: Binding<Bool>? = nil,
        favorites: [HAMoreInfoFavoritePosition] = [],
        isUnavailable: Bool = false
    ) {
        self.state = state
        self.lastChanged = lastChanged
        self.now = now
        self.color = color
        self.position = position
        self.buttons = buttons
        self.toggle = toggle
        self.favorites = favorites
        self.isUnavailable = isUnavailable
    }

    private var hasSliders: Bool { position != nil }
    private var hasButtons: Bool { buttons != nil || toggle != nil }

    public var body: some View {
        HAMoreInfoLayout {
            HAMoreInfoStateHeader(state: state, lastChanged: lastChanged, now: now)
        } controls: {
            HStack(spacing: DesignSystem.Spaces.three) {
                if hasSliders, !(showsButtons && hasButtons) {
                    if let position {
                        HAStateControlSlider(value: position, mode: .end, color: color, isDisabled: isUnavailable)
                    }
                } else if let toggle {
                    HAStateControlToggle(
                        isOn: toggle,
                        onColor: color,
                        offColor: color,
                        iconOn: .valveOpenIcon,
                        iconOff: .valveClosedIcon,
                        isDisabled: isUnavailable
                    )
                } else if let buttons {
                    buttons
                }
            }
            if hasSliders, hasButtons {
                HAIconButtonGroup {
                    HAIconButtonToggle(
                        icon: .menuIcon,
                        label: HADesignSystemEnvironment.current.strings.coverPositionMode,
                        isSelected: Binding(get: { !showsButtons }, set: { _ in showsButtons = false })
                    )
                    HAIconButtonToggle(
                        icon: .swapVerticalIcon,
                        label: HADesignSystemEnvironment.current.strings.coverButtonsMode,
                        isSelected: Binding(get: { showsButtons }, set: { _ in showsButtons = true })
                    )
                }
            }
            if !favorites.isEmpty {
                HAMoreInfoFavoritePositions(positions: favorites, activeColor: color, isDisabled: isUnavailable)
            }
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.four) {
            HAMoreInfoValve(
                state: "Open · 50%",
                lastChanged: Date(timeIntervalSinceNow: -3060),
                now: Date(),
                color: FrontendColors.stateValveActiveColor.color,
                position: .constant(50),
                buttons: HAStateControlCoverButtons(
                    open: HAMoreInfoCommand(id: "open", icon: .valveOpenIcon, label: "Open") {},
                    stop: HAMoreInfoCommand(id: "stop", icon: .stopIcon, label: "Stop") {},
                    close: HAMoreInfoCommand(id: "close", icon: .valveClosedIcon, label: "Close") {}
                )
            )
            HAMoreInfoValve(
                state: "Open",
                lastChanged: Date(timeIntervalSinceNow: -300),
                now: Date(),
                color: FrontendColors.stateValveActiveColor.color,
                toggle: .constant(true)
            )
        }
        .padding()
    }
}

extension HAMoreInfoValve: FrontendComponent {
    public static var frontendComponentName: String { "more-info-valve" }
    public static var frontendComponentVersion: String { "2026-12-11" }
}
#endif
