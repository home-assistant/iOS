#if !os(watchOS)
import HAIconic
import SwiftUI

/// A cover's more-info dialog: a drawing of the cover that is dragged to where it should go, a
/// switch between its position and its tilt when it has both, its open, stop and close buttons
/// and its favourite positions. The SwiftUI counterpart of the frontend's `more-info-cover`.
public struct HAMoreInfoCover<Control: View>: View {
    private let state: String
    private let lastChanged: Date
    private let now: Date
    private let changedText: String?
    private let isStateAccented: Bool
    private let mode: Binding<HACoverControlMode>?
    private let positionLabel: String
    private let tiltLabel: String
    private let buttons: [HAMoreInfoCoverButton]
    private let favorites: [HAMoreInfoFavoritePosition]
    private let favoriteColor: Color
    private let isUnavailable: Bool
    private let control: Control

    /// - Parameters:
    ///   - state: The header: "Open · 50%", or the value under the finger while dragging.
    ///   - changedText: Words in place of when the state last changed: "Currently 40%" while
    ///     dragging, "Requested 70%" while the cover is on its way.
    ///   - isStateAccented: The header shows a value being set, not the cover's state.
    ///   - mode: What the drawing controls, for a cover that has both a position and a tilt.
    ///     `nil` hides the switch between them.
    ///   - positionLabel: What the two halves of that switch are called.
    ///   - buttons: Open, stop and close, as far as the cover has them.
    ///   - favorites: The positions offered as shortcuts.
    ///   - favoriteColor: Fills the favourite the cover is at.
    ///   - control: The drawing, usually ``HAStateControlCover``.
    public init(
        state: String,
        lastChanged: Date,
        now: Date,
        changedText: String? = nil,
        isStateAccented: Bool = false,
        mode: Binding<HACoverControlMode>? = nil,
        positionLabel: String = "Position",
        tiltLabel: String = "Tilt position",
        buttons: [HAMoreInfoCoverButton] = [],
        favorites: [HAMoreInfoFavoritePosition] = [],
        favoriteColor: Color = FrontendColors.stateCoverActiveColor.color,
        isUnavailable: Bool = false,
        @ViewBuilder control: () -> Control
    ) {
        self.state = state
        self.lastChanged = lastChanged
        self.now = now
        self.changedText = changedText
        self.isStateAccented = isStateAccented
        self.mode = mode
        self.positionLabel = positionLabel
        self.tiltLabel = tiltLabel
        self.buttons = buttons
        self.favorites = favorites
        self.favoriteColor = favoriteColor
        self.isUnavailable = isUnavailable
        self.control = control()
    }

    public var body: some View {
        HAMoreInfoLayout {
            HAMoreInfoStateHeader(
                state: state,
                lastChanged: lastChanged,
                now: now,
                changedText: changedText,
                isAccented: isStateAccented
            )
        } controls: {
            // `.main-control { gap: var(--ha-space-4) }`: the switch belongs to the drawing.
            VStack(spacing: DesignSystem.Spaces.two) {
                control
                if let mode {
                    HAIconButtonGroup {
                        HAIconButtonToggle(
                            icon: .arrowUpDownIcon,
                            label: positionLabel,
                            isSelected: Binding(get: { mode.wrappedValue == .position }, set: { _ in
                                mode.wrappedValue = .position
                            })
                        )
                        HAIconButtonToggle(
                            icon: .angleAcuteIcon,
                            label: tiltLabel,
                            isSelected: Binding(get: { mode.wrappedValue == .tilt }, set: { _ in
                                mode.wrappedValue = .tilt
                            })
                        )
                    }
                }
            }
            if !buttons.isEmpty {
                HAMoreInfoCoverButtons(buttons: buttons)
            }
            if !favorites.isEmpty {
                HAMoreInfoFavoritePositions(
                    positions: favorites,
                    activeColor: favoriteColor,
                    isDisabled: isUnavailable
                )
            }
        }
    }
}

#Preview {
    ScrollView {
        HAMoreInfoCover(
            state: "Open · 50%",
            lastChanged: Date(timeIntervalSinceNow: -3060),
            now: Date(),
            mode: .constant(.position),
            buttons: [
                HAMoreInfoCoverButton(id: "open", icon: .arrowUpIcon, title: "Open", label: "Open cover") {},
                HAMoreInfoCoverButton(id: "stop", icon: .stopIcon, title: "Stop", label: "Stop cover") {},
                HAMoreInfoCoverButton(id: "close", icon: .arrowDownIcon, title: "Close", label: "Close cover") {},
            ],
            favorites: [
                HAMoreInfoFavoritePosition(id: "0", title: "0%", label: "Set position to 0%") {},
                HAMoreInfoFavoritePosition(id: "50", title: "50%", label: "Set position to 50%", isActive: true) {},
            ]
        ) {
            HAStateControlCover(shape: .venetian, value: 50, position: 50, tiltOpenness: 60)
        }
        .padding()
    }
}

extension HAMoreInfoCover: FrontendComponent {
    public static var frontendComponentName: String { "more-info-cover" }
    public static var frontendComponentVersion: String { "2026-12-11" }
}
#endif
