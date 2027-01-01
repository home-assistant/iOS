#if os(tvOS)
import Foundation
import HAKit

/// What an entity's details offer the remote, by the kind of entity and the state it is in.
///
/// Everything is a button, a value moved in steps or a menu: a slider is no use to a remote that moves
/// focus.
/// What each kind of entity can do is the runtime's to say where it has rules for it.
struct TVEntityControls {
    let presenter: DashboardEntityPresenter
    let dashboardStrings: DashboardStrings
    let strings: TVDashboardStrings

    private static let percentageStep = 10.0
    private static let defaultTemperatureStep = 0.5
    private static let humidityStep = 5.0
    private static let kelvinStep = 500.0
    private static let playbackID = "playback"

    func controls(for entity: HAEntity) -> [TVEntityControl] {
        guard let domain = Domain(rawValue: entity.domain),
              entity.state != Domain.State.unavailable.rawValue else {
            return []
        }
        let attributes = DashboardEntityAttributes(entity)
        switch domain {
        case .light:
            return [power(entity, domain)] + brightness(attributes) + lightColor(entity)
        case .fan:
            return [power(entity, domain)] + fanSpeed(attributes) + choice(.fanPresetModes, entity)
                + oscillation(entity, attributes) + choice(.fanDirection, entity)
        case .humidifier:
            return [power(entity, domain)] + targetHumidity(entity) + choice(.humidifierModes, entity)
        case .waterHeater:
            return targetTemperature(attributes, entity, domain) + choice(.waterHeaterOperationModes, entity)
        case .switch, .inputBoolean, .siren, .remote, .automation:
            return [power(entity, domain)]
        case .cover:
            return cover(entity, attributes)
                + commands(FeatureCommands.coverTilt(entity, strings: dashboardStrings), domain, prefix: "tilt-")
        case .valve:
            return valve(attributes)
        case .lock:
            return [
                button("lock", strings.lock, .lockIcon, .init(domain: .lock, service: .lock)),
                button("unlock", strings.unlock, .lockOpenIcon, .init(domain: .lock, service: .unlock)),
            ]
        case .climate:
            return climate(entity, attributes)
        case .mediaPlayer:
            return mediaPlayer(entity)
        case .vacuum:
            return commands(FeatureCommands.vacuum(entity, commands: nil, strings: dashboardStrings), domain)
                + choice(.vacuumFanSpeed, entity)
        case .lawnMower:
            return commands(FeatureCommands.lawnMower(entity, commands: nil, strings: dashboardStrings), domain)
        case .counter:
            return commands(FeatureCommands.counter(entity, actions: nil, strings: dashboardStrings), domain)
        case .timer:
            return commands(FeatureCommands.timer(entity, actions: nil, strings: dashboardStrings), domain)
        case .button, .inputButton:
            return [button(
                "press",
                dashboardStrings.press,
                .gestureTapButtonIcon,
                .init(domain: domain, service: .press)
            )]
        case .scene, .script:
            return [button("run", dashboardStrings.run, .playIcon, .init(domain: domain, service: .turnOn))]
        case .number, .inputNumber:
            return number(entity, attributes, domain)
        case .select, .inputSelect:
            return choice(.selectOptions, entity)
        default:
            return []
        }
    }

    // MARK: - By kind of entity

    private func power(_ entity: HAEntity, _ domain: Domain) -> TVEntityControl {
        let isOn = presenter.isActive(entity)
        return button(
            "power",
            isOn ? strings.turnOff : strings.turnOn,
            .powerIcon,
            .init(domain: domain, service: isOn ? .turnOff : .turnOn),
            isOn: isOn
        )
    }

    private func brightness(_ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        // A light that is off, or that is only on or off, has no brightness to say.
        guard let brightness = attributes.number("brightness") else {
            return []
        }
        // Rounded as the frontend does, and never to zero, which would turn the light off.
        let percentage = max((brightness / 255 * 100).rounded(), 1)
        return [percentageStepper("brightness", strings.brightness, percentage, minimum: 1) {
            .init(domain: .light, service: .turnOn, data: ["brightness_pct": .number($0)])
        }]
    }

    /// Its whites, its colours and its effects, while it is on: picking one would turn it on.
    private func lightColor(_ entity: HAEntity) -> [TVEntityControl] {
        guard presenter.isActive(entity) else {
            return []
        }
        var controls: [TVEntityControl] = []
        if LightColorRules.supportsColorTemperature(entity) {
            controls.append(whites(entity))
        }
        if LightColorRules.supportsColor(entity) {
            let current = LightColorRules.isInColorMode(entity)
                ? LightColorRules.hsColor(entity).flatMap { TVLightColor(hue: $0.hue) }
                : nil
            controls.append(TVEntityControl(id: "color", label: dashboardStrings.favoriteColorMode, kind: .choice(
                icon: .paletteIcon,
                options: TVLightColor.allCases.map { color in
                    .init(
                        label: DashboardColorName(rawValue: color.rawValue).map(strings.colorName) ?? color.rawValue,
                        call: .init(
                            domain: .light,
                            service: .turnOn,
                            data: ["hs_color": .array([.number(color.hue), .number(100)])]
                        ),
                        isOn: color == current
                    )
                }
            )))
        }
        return controls + choice(.lightEffect, entity)
    }

    /// The whites a light can take, half a thousand kelvin apart. The one marked is the nearest to the
    /// light's own.
    private func whites(_ entity: HAEntity) -> TVEntityControl {
        let range = LightColorRules.kelvinRange(entity)
        let first = (range.lowerBound / Self.kelvinStep).rounded(.up) * Self.kelvinStep
        var whites = Array(stride(from: first, through: range.upperBound, by: Self.kelvinStep))
        if whites.isEmpty {
            whites = [range.lowerBound]
        }
        let kelvin = LightColorRules.isInColorMode(entity) ? nil : LightColorRules.kelvin(entity)
        let current = kelvin.flatMap { kelvin in whites.min { abs($0 - kelvin) < abs($1 - kelvin) } }
        return TVEntityControl(id: "color_temp", label: dashboardStrings.lightColorTemperature, kind: .choice(
            icon: .thermometerIcon,
            options: whites.map { white in
                .init(
                    label: "\(Int(white)) K",
                    call: .init(domain: .light, service: .turnOn, data: LightColorRules.data(kelvin: white)),
                    isOn: white == current
                )
            }
        ))
    }

    private func oscillation(_ entity: HAEntity, _ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        guard attributes.supports(FanFeature.oscillate.rawValue) else {
            return []
        }
        let isOscillating = attributes.bool("oscillating") == true
        return [button(
            "oscillating",
            presenter.attributeName("oscillating", of: entity),
            .arrowOscillatingIcon,
            .init(domain: .fan, service: .oscillate, data: ["oscillating": .bool(!isOscillating)]),
            isOn: isOscillating
        )]
    }

    private func targetHumidity(_ entity: HAEntity) -> [TVEntityControl] {
        guard let target = HumidifierTargetHumidity(entity), let value = target.value else {
            return []
        }
        return [stepper(
            "humidity",
            presenter.attributeName("humidity", of: entity),
            "\(Int(value.rounded()))%",
            value: value,
            step: Self.humidityStep,
            range: target.min ... max(target.max, target.min)
        ) {
            .init(domain: .humidifier, service: .setHumidity, data: HumidifierTargetHumidity.data($0))
        }]
    }

    private func fanSpeed(_ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        guard let percentage = attributes.number("percentage") else {
            return []
        }
        let step = max(attributes.number("percentage_step") ?? Self.percentageStep, 1)
        return [percentageStepper("speed", strings.speed, percentage, step: step) {
            .init(domain: .fan, service: .setPercentage, data: ["percentage": .number($0.rounded())])
        }]
    }

    /// What the valve says it can do: the server refuses the rest.
    private func valve(_ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        let features = Int(attributes.number("supported_features") ?? 0)
        return [
            ValveFeature.open.isSupported(by: features)
                ? button("open", strings.open, .valveOpenIcon, .init(domain: .valve, service: .openValve)) : nil,
            ValveFeature.stop.isSupported(by: features)
                ? button("stop", strings.stop, .stopIcon, .init(domain: .valve, service: .stopValve)) : nil,
            ValveFeature.close.isSupported(by: features)
                ? button("close", strings.close, .valveClosedIcon, .init(domain: .valve, service: .closeValve)) : nil,
        ].compactMap(\.self)
    }

    /// What the cover says it can do: the server refuses the rest.
    private func cover(_ entity: HAEntity, _ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        let rules = CoverRules(state: entity.state, attributes: entity.attributes.dictionary)
        var controls = [
            rules.supports(.open)
                ? button("open", strings.open, .arrowUpIcon, .init(domain: .cover, service: .openCover)) : nil,
            rules.supports(.stop)
                ? button("stop", strings.stop, .stopIcon, .init(domain: .cover, service: .stopCover)) : nil,
            rules.supports(.close)
                ? button("close", strings.close, .arrowDownIcon, .init(domain: .cover, service: .closeCover)) : nil,
        ].compactMap(\.self)
        if rules.canSetValue(.position), let position = attributes.number("current_position") {
            controls.append(percentageStepper("position", strings.position, position) {
                .init(domain: .cover, service: .setCoverPosition, data: ["position": .number($0)])
            })
        }
        return controls
    }

    private func climate(_ entity: HAEntity, _ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        let modes = entity.attributes.dictionary["hvac_modes"] as? [String] ?? []
        return targetTemperature(attributes, entity, .climate) + modes.map { mode in
            button(
                "mode-\(mode)",
                presenter.stateName(mode, of: entity),
                ClimateHvacMode.icon(forMode: mode),
                .init(domain: .climate, service: .setHvacMode, data: ["hvac_mode": .string(mode)]),
                isOn: mode == entity.state
            )
        }
            + choice(.climatePresetModes, entity) + choice(.climateFanModes, entity)
            + choice(.climateSwingModes, entity) + choice(.climateSwingHorizontalModes, entity)
    }

    /// The temperature aimed for, or the two it is kept between.
    private func targetTemperature(
        _ attributes: DashboardEntityAttributes,
        _ entity: HAEntity,
        _ domain: Domain
    ) -> [TVEntityControl] {
        let step = attributes.number("target_temp_step") ?? Self.defaultTemperatureStep
        let low = attributes.number("min_temp") ?? -.infinity
        let high = attributes.number("max_temp") ?? .infinity
        func control(
            _ attribute: String,
            _ label: String,
            _ value: Double,
            _ range: ClosedRange<Double>,
            data: @escaping (Double) -> [String: HADashboardValue]
        ) -> TVEntityControl {
            stepper(
                attribute, label, presenter.attributeText(attribute, of: entity), value: value, step: step, range: range
            ) {
                .init(domain: domain, service: .setTemperature, data: data($0))
            }
        }
        if let target = attributes.number("temperature") {
            return [control("temperature", strings.temperature, target, low ... max(high, low)) {
                ["temperature": .number($0)]
            }]
        }
        guard let from = attributes.number("target_temp_low"), let to = attributes.number("target_temp_high") else {
            return []
        }
        // The server takes the two together, and neither may pass the other.
        return [
            control(
                "target_temp_low", presenter.attributeName("target_temp_low", of: entity), from, low ... max(to, low)
            ) {
                ["target_temp_low": .number($0), "target_temp_high": .number(to)]
            },
            control(
                "target_temp_high", presenter.attributeName("target_temp_high", of: entity), to, from ... max(
                    high,
                    from
                )
            ) {
                ["target_temp_low": .number(from), "target_temp_high": .number($0)]
            },
        ]
    }

    private func mediaPlayer(_ entity: HAEntity) -> [TVEntityControl] {
        let attributes = entity.attributes.dictionary
        let buttons = MediaPlayerPresentation.buttons(
            entityId: entity.entityId,
            state: entity.state,
            attributes: attributes
        )
        // What is pressed most comes first, which is where focus starts, and power last, where a stray
        // press does not reach it.
        let isPlayback = { (media: MediaPlayerButton) in media.control == .play || media.control == .pause }
        let isPower = { (media: MediaPlayerButton) in media.control == .turnOn || media.control == .turnOff }
        func control(_ media: MediaPlayerButton) -> TVEntityControl {
            button(
                // One button under two names, so that focus stays on it as it turns into the other.
                isPlayback(media) ? Self.playbackID : media.control.rawValue,
                strings.mediaControl(media.control),
                media.icon,
                .init(
                    domain: .mediaPlayer,
                    service: media.control.service,
                    data: MediaPlayerPresentation.data(for: media.control, attributes: attributes)
                )
            )
        }
        // A player that cannot tell what it is doing offers both, which are then two buttons.
        let playback = buttons.filter(isPlayback)
        var controls = playback.count > 1
            ? playback
            .map { TVEntityControl(id: $0.control.rawValue, label: control($0).label, kind: control($0).kind) }
            : playback.map(control)
        controls += buttons.filter { !isPlayback($0) && !isPower($0) }.map(control)
        if MediaPlayerVolume.supports(entity), let volume = MediaPlayerVolume.percentage(of: entity) {
            controls.append(percentageStepper(
                "volume",
                strings.volume,
                volume,
                step: MediaPlayerVolume.defaultStep
            ) {
                .init(domain: .mediaPlayer, service: .volumeSet, data: MediaPlayerVolume.data(percentage: $0))
            })
            if MediaPlayerVolume.showsMuteButton(entity, option: nil) {
                let isMuted = MediaPlayerVolume.isMuted(entity)
                controls.append(button(
                    "mute",
                    isMuted ? strings.unmute : strings.mute,
                    MediaPlayerVolume.muteIcon(isMuted: isMuted),
                    .init(domain: .mediaPlayer, service: .volumeMute, data: MediaPlayerVolume.muteData(entity)),
                    isOn: isMuted
                ))
            }
        }
        return controls + choice(.mediaPlayerSource, entity) + choice(.mediaPlayerSoundMode, entity)
            + buttons.filter(isPower).map(control)
    }

    private func number(
        _ entity: HAEntity,
        _ attributes: DashboardEntityAttributes,
        _ domain: Domain
    ) -> [TVEntityControl] {
        guard let value = Double(entity.state) else {
            return []
        }
        return [stepper(
            "value",
            strings.value,
            presenter.stateText(entity),
            value: value,
            step: attributes.number("step") ?? 1,
            range: (attributes.number("min") ?? -.infinity) ... (attributes.number("max") ?? .infinity)
        ) {
            .init(domain: domain, service: .setValue, data: ["value": .number($0)])
        }]
    }

    // MARK: - Pieces

    /// One of the entity's modes, by the runtime's rules for the card feature that picks it.
    private func choice(_ kind: HADashboardCardFeatureKind, _ entity: HAEntity) -> [TVEntityControl] {
        guard let feature = ModeSelectFeature(kind: kind), feature.supports(entity) else {
            return []
        }
        let current = feature.value(of: entity)
        return [TVEntityControl(
            id: feature.attribute,
            label: presenter.attributeName(feature.attribute, of: entity),
            kind: .choice(
                icon: feature.menuIcon ?? .formatListBulletedIcon,
                options: feature.modes(of: entity, chosen: nil).map { mode in
                    .init(
                        label: feature.valueIsState
                            ? presenter.stateName(mode, of: entity)
                            : presenter.attributeText(feature.attribute, of: entity, value: mode),
                        call: .init(
                            domain: feature.actionDomain(for: entity),
                            service: feature.service,
                            data: feature.data(for: mode)
                        ),
                        isOn: mode == current
                    )
                }
            )
        )]
    }

    private func commands(
        _ buttons: [FeatureCommandButton],
        _ domain: Domain,
        prefix: String = ""
    ) -> [TVEntityControl] {
        buttons.filter { !$0.isDisabled }.map { command in
            button(prefix + command.id, command.label, command.icon, .init(domain: domain, service: command.service))
        }
    }

    private func button(
        _ id: String,
        _ label: String,
        _ icon: MaterialDesignIcons,
        _ call: TVEntityControl.Call,
        isOn: Bool = false
    ) -> TVEntityControl {
        TVEntityControl(id: id, label: label, kind: .button(icon: icon, call: call, isOn: isOn))
    }

    private func percentageStepper(
        _ id: String,
        _ label: String,
        _ value: Double,
        step: Double = Self.percentageStep,
        minimum: Double = 0,
        call: (Double) -> TVEntityControl.Call
    ) -> TVEntityControl {
        stepper(id, label, "\(Int(value.rounded()))%", value: value, step: step, range: minimum ... 100, call: call)
    }

    private func stepper(
        _ id: String,
        _ label: String,
        _ text: String,
        value: Double,
        step: Double,
        range: ClosedRange<Double>,
        call: (Double) -> TVEntityControl.Call
    ) -> TVEntityControl {
        let length = range.upperBound - range.lowerBound
        return TVEntityControl(id: id, label: label, kind: .stepper(.init(
            value: text,
            fraction: length.isFinite && length > 0 ? min(max((value - range.lowerBound) / length, 0), 1) : nil,
            decrease: value > range.lowerBound ? call(max(value - step, range.lowerBound)) : nil,
            increase: value < range.upperBound ? call(min(value + step, range.upperBound)) : nil
        )))
    }
}
#endif
