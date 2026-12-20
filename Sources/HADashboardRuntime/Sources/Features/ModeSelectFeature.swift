import HAKit

/// A card feature that picks one of an entity's modes, from a menu or a row of icons: the
/// frontend's `HuiModeSelectCardFeatureBase` and the features built on it (a fan's presets, a
/// thermostat's modes, a select's options, a player's sources…).
///
/// It says where the mode is read, which modes there are, and the action that sets one. Drawing
/// it is the renderer's.
public struct ModeSelectFeature: Equatable, Sendable {
    /// The attribute holding the mode, and the name the action sends it under.
    public let attribute: String
    /// The attribute listing the modes.
    public let modesAttribute: String
    public let domain: Domain
    public let service: Service
    /// Whether the mode is the entity's state rather than its `attribute`, as for a thermostat.
    public let valueIsState: Bool
    /// The feature flag the entity needs for the feature to show, if it needs one.
    public let requiredFeature: Int?
    /// The domains the feature works for.
    public let domains: Set<Domain>
    /// The way the modes are drawn when the feature does not say.
    public let defaultStyle: HADashboardCardFeatureStyle
    /// Whether the modes can be drawn as a row of icons at all.
    public let allowsIcons: Bool
    /// Whether the menu names the setting above the mode picked.
    public let showsLabel: Bool
    /// The icon of the menu's button, when the mode picked has none.
    public let menuIcon: MaterialDesignIcons?
    /// How the modes are put in order before the feature's own choice of them.
    let order: ModeSelectOrder
    /// The modes of a feature that offers the same ones to every entity, such as a fan's two
    /// directions, rather than the ones the entity lists.
    let fixedModes: [String]?

    /// The feature of a kind, for the kinds that pick a mode.
    public init?(kind: HADashboardCardFeatureKind) {
        switch kind {
        case .fanPresetModes:
            self.init(
                "preset_mode", "preset_modes", .fan, .setPresetMode,
                feature: FanFeature.presetMode.rawValue, menuIcon: .tuneVariantIcon
            )
        case .climatePresetModes:
            self.init(
                "preset_mode", "preset_modes", .climate, .setPresetMode,
                feature: ClimateEntityFeature.presetMode.rawValue, menuIcon: .tuneVariantIcon
            )
        case .climateFanModes:
            self.init(
                "fan_mode", "fan_modes", .climate, .setFanMode,
                feature: ClimateEntityFeature.fanMode.rawValue, menuIcon: .fanIcon
            )
        case .climateSwingModes:
            self.init(
                "swing_mode", "swing_modes", .climate, .setSwingMode,
                feature: ClimateEntityFeature.swingMode.rawValue, menuIcon: .arrowOscillatingIcon
            )
        case .climateSwingHorizontalModes:
            self.init(
                "swing_horizontal_mode", "swing_horizontal_modes", .climate, .setSwingHorizontalMode,
                feature: ClimateEntityFeature.swingHorizontalMode.rawValue, menuIcon: .arrowOscillatingIcon
            )
        case .climateHvacModes:
            self.init(
                "hvac_mode", "hvac_modes", .climate, .setHvacMode,
                valueIsState: true, menuIcon: .thermostatIcon, defaultStyle: .icons, order: .hvac
            )
        case .humidifierModes:
            self.init(
                "mode", "available_modes", .humidifier, .setMode,
                feature: HumidifierFeature.modes.rawValue, menuIcon: .tuneVariantIcon
            )
        case .waterHeaterOperationModes:
            self.init(
                "operation_mode", "operation_list", .waterHeater, .setOperationMode,
                valueIsState: true, menuIcon: .waterBoilerIcon, defaultStyle: .icons, order: .waterHeater
            )
        case .selectOptions:
            self.init(
                "option", "options", .select, .selectOption,
                valueIsState: true, allowsIcons: false, domains: [.select, .inputSelect]
            )
        case .mediaPlayerSource:
            self.init(
                "source", "source_list", .mediaPlayer, .selectSource,
                feature: MediaPlayerFeature.selectSource.rawValue, allowsIcons: false, showsLabel: true
            )
        case .mediaPlayerSoundMode:
            self.init(
                "sound_mode", "sound_mode_list", .mediaPlayer, .selectSoundMode,
                feature: MediaPlayerFeature.selectSoundMode.rawValue, allowsIcons: false, showsLabel: true
            )
        case .vacuumFanSpeed:
            self.init(
                "fan_speed", "fan_speed_list", .vacuum, .setFanSpeed,
                feature: VacuumFeature.fanSpeed.rawValue, menuIcon: .fanIcon
            )
        case .fanDirection:
            // A fan turns one of two ways, whatever it lists: the frontend's `FAN_DIRECTIONS`.
            self.init(
                "direction", "direction", .fan, .setDirection,
                feature: FanFeature.direction.rawValue, defaultStyle: .icons,
                fixedModes: FanDirection.allCases.map(\.rawValue)
            )
        case .lightEffect:
            // An effect is set by turning the light on with it.
            self.init(
                "effect", "effect_list", .light, .turnOn,
                feature: LightFeature.effect.rawValue, allowsIcons: false, menuIcon: .creationIcon
            )
        default:
            return nil
        }
    }

    // swiftlint:disable:next function_default_parameter_at_end
    private init(
        _ attribute: String,
        _ modesAttribute: String,
        _ domain: Domain,
        _ service: Service,
        valueIsState: Bool = false,
        feature: Int? = nil,
        allowsIcons: Bool = true,
        showsLabel: Bool = false,
        menuIcon: MaterialDesignIcons? = nil,
        defaultStyle: HADashboardCardFeatureStyle = .dropdown,
        order: ModeSelectOrder = .server,
        domains: Set<Domain>? = nil,
        fixedModes: [String]? = nil
    ) {
        self.attribute = attribute
        self.modesAttribute = modesAttribute
        self.domain = domain
        self.service = service
        self.valueIsState = valueIsState
        self.requiredFeature = feature
        self.domains = domains ?? [domain]
        self.defaultStyle = defaultStyle
        self.allowsIcons = allowsIcons
        self.showsLabel = showsLabel
        self.menuIcon = menuIcon
        self.order = order
        self.fixedModes = fixedModes
    }

    public static func == (lhs: ModeSelectFeature, rhs: ModeSelectFeature) -> Bool {
        lhs.attribute == rhs.attribute && lhs.modesAttribute == rhs.modesAttribute && lhs.domain == rhs.domain
            && lhs.service == rhs.service && lhs.valueIsState == rhs.valueIsState
    }

    /// Whether the entity can show the feature.
    public func supports(_ entity: HAEntity) -> Bool {
        guard let domain = Domain(rawValue: entity.domain), domains.contains(domain) else {
            return false
        }
        let attributes = DashboardEntityAttributes(entity)
        if let requiredFeature, !attributes.supports(requiredFeature) {
            return false
        }
        return fixedModes != nil || !attributes.strings(modesAttribute).isEmpty
    }

    /// Whether the modes are drawn as a row of icons, for the style the feature asks for.
    public func drawsIcons(style: HADashboardCardFeatureStyle?) -> Bool {
        allowsIcons && (style == .icons || (style == nil && defaultStyle == .icons))
    }

    /// The mode the entity is in.
    public func value(of entity: HAEntity) -> String? {
        valueIsState ? entity.state : DashboardEntityAttributes(entity).string(attribute)
    }

    /// The modes to pick from: the entity's, in order, limited to the ones the feature chose.
    public func modes(of entity: HAEntity, chosen: [String]?) -> [String] {
        let modes = order.sorted(fixedModes ?? DashboardEntityAttributes(entity).strings(modesAttribute))
        guard let chosen else {
            return modes
        }
        return chosen.filter(modes.contains)
    }

    /// The icon a mode has when the entity's integration gives it none: the one Home Assistant
    /// gives the attribute's value for every entity of the domain, as `ha-attribute-icon` falls
    /// back to.
    public func defaultIcon(for mode: String) -> MaterialDesignIcons? {
        domain == .fan && attribute == "direction" ? FanDirection(rawValue: mode)?.icon : nil
    }

    /// What the action that sets a mode is sent with, besides the entity.
    public func data(for mode: String) -> [String: HADashboardValue] {
        [attribute: .string(mode)]
    }

    /// The domain of the action for the entity: a select's own, which may be an `input_select`.
    public func actionDomain(for entity: HAEntity) -> Domain {
        Domain(rawValue: entity.domain).flatMap { domains.contains($0) ? $0 : nil } ?? domain
    }
}
