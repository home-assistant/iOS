import Foundation
import HAKit
import SwiftUI

extension WatchEntityScreenBuilder {
    /// The colour behind a large button whose entity is doing nothing.
    static var restingColor: Color { Color(white: 0.16) }

    func vacuum() -> WatchEntityScreen {
        let capabilities = VacuumCapabilities(entity: entity)
        let cleaning = state == "cleaning"
        let pauses = cleaning && capabilities.supportsPause
        let action: WatchEntityAction? = pauses
            ? call(.pause, expectedState: "paused")
            : (capabilities.supportsStart ? call(.start, expectedState: "cleaning") : nil)
        let fanSpeeds = capabilities.supportsFanSpeed && !capabilities.fanSpeedList.isEmpty ? optionsMenu(
            title: L10n.Vacuum.Control.FanSpeed.title,
            options: capabilities.fanSpeedList,
            selected: capabilities.fanSpeed,
            service: .setFanSpeed,
            key: "fan_speed"
        ) : nil
        let top = moreButton([
            capabilities.supportsCleanArea ? .init(
                id: "rooms", title: L10n.Vacuum.Control.CleanAreas.title, icon: .floorPlanIcon, action: .rooms
            ) : nil,
            fanSpeeds.map { settingItem($0, icon: .fanIcon) },
            capabilities.supportsLocate ? .init(
                id: "locate", title: L10n.Vacuum.Control.locate, icon: .mapMarkerRadiusIcon, action: call(.locate)
            ) : nil,
        ])
        return WatchEntityScreen(
            content: .button(.init(
                symbol: .system(pauses ? .pauseFill : .playFill),
                title: stateText,
                caption: capabilities.batteryLevel
                    .map { L10n.Vacuum.Control.battery(format($0, fractionDigits: 0) + "%") },
                color: isActive ? color : Self.restingColor,
                action: action
            )),
            top: top,
            leading: capabilities.supportsReturnHome && state != "docked"
                ? button(.houseFill, L10n.Vacuum.Control.returnToBase, call(.returnToBase, expectedState: "returning"))
                : nil,
            trailing: capabilities.supportsStop && isActive
                ? button(.stopFill, L10n.Vacuum.Control.stop, call(.stop, expectedState: "idle")) : nil
        )
    }

    func lawnMower() -> WatchEntityScreen {
        let mowing = state == "mowing"
        let pauses = mowing && LawnMowerFeature.pause.isSupported(by: features)
        let action: WatchEntityAction? = pauses
            ? call(.pause, expectedState: "paused")
            :
            (
                LawnMowerFeature.startMowing
                    .isSupported(by: features) ? call(.startMowing, expectedState: "mowing") : nil
            )
        return WatchEntityScreen(
            content: .button(.init(
                symbol: .system(pauses ? .pauseFill : .playFill),
                title: stateText,
                caption: double("battery_level")
                    .map { L10n.Vacuum.Control.battery(format($0, fractionDigits: 0) + "%") },
                color: isActive ? color : Self.restingColor,
                action: action
            )),
            leading: LawnMowerFeature.dock.isSupported(by: features) && state != "docked" ? button(
                .houseFill,
                FrontendStrings.uiDialogsMoreInfoControlLawnMowerDock,
                call(.dock, expectedState: "returning")
            ) : nil
        )
    }

    func button() -> WatchEntityScreen {
        pressScreen(title: FrontendStrings.uiCardButtonPress, action: call(.press))
    }

    func scene() -> WatchEntityScreen {
        pressScreen(title: FrontendStrings.uiCardSceneActivate, action: call(.turnOn))
    }

    func script() -> WatchEntityScreen {
        guard isOn else {
            return pressScreen(title: FrontendStrings.uiCardScriptRunScript, action: call(
                .turnOn,
                expectedState: Domain.State.on.rawValue
            ), symbol: .system(.playFill))
        }
        return WatchEntityScreen(content: .button(.init(
            symbol: .system(.stopFill),
            title: stateText,
            color: color,
            isRunning: true,
            action: call(.turnOff, expectedState: Domain.State.off.rawValue)
        )))
    }

    /// Something that is only pressed: its icon on a large button, and when it was last pressed.
    private func pressScreen(
        title: String,
        action: WatchEntityAction,
        symbol: WatchEntitySymbol? = nil
    ) -> WatchEntityScreen {
        // These report when they were last used as their state, or `unknown` when never.
        let last = Self.date(from: state).map(relative)
            ?? string("last_triggered").flatMap(Self.date(from:)).map(relative)
        return WatchEntityScreen(content: .button(.init(
            symbol: symbol ?? .icon(icon),
            title: title,
            caption: last,
            color: Self.restingColor,
            action: action
        )))
    }
}
