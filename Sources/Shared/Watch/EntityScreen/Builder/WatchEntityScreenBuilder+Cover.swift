import Foundation
import HAKit
import SFSafeSymbols
import SwiftUI

extension WatchEntityScreenBuilder {
    func cover() -> WatchEntityScreen {
        let capabilities = CoverCapabilities(entity: entity)
        let open = color(forState: Domain.State.open.rawValue)
        // The frontend's own rule: these open sideways, everything else upwards.
        let sideways = ["curtain", "awning", "door", "gate"].contains(deviceClass ?? "")
        let origin: WatchEntityFill.Origin = deviceClass == "curtain" ? .sides : (sideways ? .side : .top)
        let decoration: WatchEntityFill.Decoration = deviceClass == "blind"
            ? .slats(gap: 12) : (deviceClass == "shutter" ? .slats(gap: 18) : .none)
        let canTilt = CoverFeature.setTiltPosition.isSupported(by: features)
        let tiltButton = canTilt ? button(
            .angle,
            FrontendStrings.uiCardCoverTiltPosition,
            isOn: isAlternate,
            .alternate
        ) : nil
        let bars = (
            capabilities.supportsOpen ? button(
                sideways ? .arrowLeftAndRight : .arrowUp,
                FrontendStrings.uiCardCoverOpenCover,
                call(isAlternate ? .openCoverTilt : .openCover)
            ) : nil,
            capabilities.supportsStop ? button(
                .stopFill,
                FrontendStrings.uiCardCoverStopCover,
                call(isAlternate ? .stopCoverTilt : .stopCover)
            ) : nil,
            capabilities.supportsClose ? button(
                sideways ? .arrowRightAndLineVerticalAndArrowLeft : .arrowDown,
                FrontendStrings.uiCardCoverCloseCover,
                call(isAlternate ? .closeCoverTilt : .closeCover)
            ) : nil
        )
        if isAlternate, canTilt {
            let tilt = double("current_tilt_position") ?? 0
            // No icon, as on a thermostat: the label says what the number is, and between the name
            // above and the buttons below there is no room for both.
            let fill = WatchEntityFill(
                label: FrontendStrings.uiCardCoverTiltPosition,
                value: format(tilt, fractionDigits: 0),
                unit: "%",
                warning: warning,
                level: tilt / 100,
                color: open,
                usesDarkText: Self.usesDarkText(on: open)
            )
            return WatchEntityScreen(
                content: .fill(fill),
                top: tiltButton,
                leading: bars.0,
                center: bars.1,
                trailing: bars.2,
                level: .init(kind: .coverTilt, value: tilt, range: 0 ... 100, step: 1)
            )
        }
        guard capabilities.supportsSetPosition, let position = capabilities.currentPosition else {
            // No position to show: the state is the screen, half covered while it moves.
            let moving = [Domain.State.opening.rawValue, Domain.State.closing.rawValue].contains(state)
            var fill = stateFill(active: state != Domain.State.closed.rawValue, color: open)
            fill.level = moving ? 0.5 : (state == Domain.State.closed.rawValue ? 0 : 1)
            fill.origin = moving ? origin : .bottom
            return WatchEntityScreen(
                content: .fill(fill),
                top: tiltButton,
                center: moving ? bars.1 : nil,
                tap: moving ? nil : call(.toggle)
            )
        }
        let isEnd = position <= 0 || position >= 100
        let fill = WatchEntityFill(
            icon: icon,
            value: isEnd ? stateText : format(position, fractionDigits: 0),
            unit: isEnd ? nil : "%",
            warning: warning,
            level: 1 - position / 100,
            color: open,
            usesDarkText: Self.usesDarkText(on: open),
            origin: origin,
            decoration: decoration
        )
        return WatchEntityScreen(
            content: .fill(fill),
            top: tiltButton,
            leading: bars.0,
            center: bars.1,
            trailing: bars.2,
            level: .init(kind: .coverPosition, value: position, range: 0 ... 100, step: 1, isInverted: true)
        )
    }

    func valve() -> WatchEntityScreen {
        let open = color(forState: Domain.State.open.rawValue)
        let leading = ValveFeature.open.isSupported(by: features)
            ? button(.arrowUp, FrontendStrings.uiCardValveOpenValve, call(.openValve)) : nil
        let center = ValveFeature.stop.isSupported(by: features)
            ? button(.stopFill, FrontendStrings.uiCardValveStopValve, call(.stopValve)) : nil
        let trailing = ValveFeature.close.isSupported(by: features)
            ? button(.arrowDown, FrontendStrings.uiCardValveCloseValve, call(.closeValve)) : nil
        guard ValveFeature.setPosition.isSupported(by: features), let position = double("current_position") else {
            return WatchEntityScreen(
                content: .fill(stateFill(active: state != Domain.State.closed.rawValue, color: open)),
                center: center,
                tap: call(.toggle)
            )
        }
        let isEnd = position <= 0 || position >= 100
        let fill = WatchEntityFill(
            icon: icon,
            value: isEnd ? stateText : format(position, fractionDigits: 0),
            unit: isEnd ? nil : "%",
            warning: warning,
            level: position / 100,
            color: open,
            usesDarkText: Self.usesDarkText(on: open)
        )
        return WatchEntityScreen(
            content: .fill(fill),
            leading: leading,
            center: center,
            trailing: trailing,
            level: .init(kind: .valvePosition, value: position, range: 0 ... 100, step: 1)
        )
    }

    func lock() -> WatchEntityScreen {
        let locked = Domain.State.locked.rawValue
        let unlocked = Domain.State.unlocked.rawValue
        let capabilities = LockCapabilities(entity: entity)
        var fill = stateFill(active: true)
        var screen = WatchEntityScreen(content: .fill(fill))
        switch state {
        case locked:
            fill.caption = L10n.Watch.EntityScreen.holdToUnlock
            fill.holdColor = color(forState: Domain.State.unlocking.rawValue)
            screen.hold = call(.unlock, expectedState: Domain.State.unlocking.rawValue)
        case Domain.State.unlocking.rawValue, Domain.State.locking.rawValue:
            // The new colour rises over the one the lock is leaving, until the server says it is there.
            fill.level = 0.6
            fill.base = color(forState: state == Domain.State.unlocking.rawValue ? locked : unlocked)
            fill.caption = nil
        case Domain.State.jammed.rawValue:
            // The state can't say which way the bolt is, so both are offered.
            screen.leading = button(.lockFill, L10n.Component.Lock.lock, call(.lock))
            screen.trailing = button(.lockOpenFill, L10n.Component.Lock.unlock, call(.unlock))
        default:
            screen.tap = call(.lock, expectedState: Domain.State.locking.rawValue)
        }
        if capabilities.supportsOpen, state == unlocked {
            screen.trailing = WatchEntityButton(
                symbol: .icon(.doorOpenIcon),
                title: L10n.Component.Lock.openDoor,
                action: .confirm(title: L10n.Component.Lock.openDoorConfirm, command(.open))
            )
        }
        screen.content = .fill(fill)
        return screen
    }
}
