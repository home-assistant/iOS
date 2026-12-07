import Foundation
import GRDB

/// A modern watch complication built from a Home Assistant entity (auto-designed) or a custom
/// template. Unlike `WatchComplication`, it targets one of the four WidgetKit accessory families and
/// is rendered by the watch itself: entity icon/name are denormalized here at build time, and the
/// watch fetches only the live state over REST. Persisted in GRDB and synced to the watch.
///
/// This is a pure, extension-safe model (Foundation + GRDB only) so a watch widget extension can
/// decode and render it without linking the full app. UI-only helpers (localized family/style titles)
/// and the `Current.database()`-backed queries live in extensions in the `Shared` module.
public struct WatchComplicationConfig: Codable, FetchableRecord, PersistableRecord, Equatable, Identifiable {
    public static var databaseTableName: String { GRDBDatabaseTable.watchComplicationConfig.rawValue }

    /// Posted after a config is created/edited/deleted so list views can refresh.
    public static let didChangeNotification = Notification.Name("watchComplicationConfigsDidChange")

    public enum Kind: String, Codable, CaseIterable { case entity, customTemplate }

    /// How a gauge/ring is drawn for a circular complication. `open` is the ~270° arc gauge
    /// (`.accessoryCircular`) that can show min/max labels; `capacity` is the full closed ring
    /// (`.accessoryCircularCapacity`). Other families ignore this and draw their family-appropriate gauge.
    public enum GaugeStyle: String, Codable, CaseIterable, Identifiable {
        case open
        case capacity
        public var id: String { rawValue }
    }

    /// How the corner family's bezel value indicator is drawn. WidgetKit's native `Gauge` and
    /// `ProgressView` produce different watch-face presentations, so the corner family exposes both.
    public enum CornerGaugeDisplay: String, Codable, CaseIterable, Identifiable {
        case gauge
        case progress
        public var id: String { rawValue }
    }

    /// The four modern WidgetKit accessory families.
    public enum Family: String, Codable, CaseIterable, Identifiable {
        case circular
        case rectangular
        case inline
        case corner
        public var id: String { rawValue }
    }

    public var id: String
    public var serverId: String
    public var widgetFamily: Family
    public var kind: Kind
    public var name: String?

    // Entity kind (denormalized so the watch needs no entity registry)
    public var entityId: String?
    public var entityDisplayName: String?
    public var iconName: String?
    public var iconColor: String?
    /// Hex color for the complication's text. Global (not per-size), like `iconColor`: a color is a
    /// property of the complication, not of one of its sizes. A `FamilyOptions.textColor` still
    /// overrides it for its own size, so configs saved while the color was per-size only render
    /// unchanged.
    public var textColor: String?
    /// Attribute used for a gauge/ring value; `nil` uses the entity state. Only meaningful when numeric.
    public var gaugeAttribute: String?
    /// Attribute whose value is shown as the complication's text (and used as the gauge basis when no
    /// dedicated `gaugeAttribute` is set); `nil` shows the entity state. Global — the value text is
    /// shared across sizes.
    public var valueAttribute: String?
    /// Number of decimal places for a numeric value; `nil` follows Home Assistant's display precision.
    /// Global — the value text is shared across sizes.
    public var valuePrecision: Int?
    /// A custom unit shown after the value; `nil`/empty resolves the unit automatically (the state's
    /// unit_of_measurement, or an attribute's resolved unit). Global — the value text is shared across sizes.
    public var unitOverride: String?
    public var gaugeMin: Double?
    public var gaugeMax: Double?
    /// Whether to show the state value as text (vs. icon-only). Base default; can be overridden per size.
    public var showValue: Bool
    /// Whether to append the entity's unit of measurement to the value. Nullable so pre-existing rows
    /// (NULL) default to visible; see `showsUnit()`.
    public var showUnit: Bool?
    /// Whether the complication is shown while the display is dimmed (wrist down / always-on). Nullable
    /// so pre-existing rows (NULL) default to visible; see `showsWhenInactive()`.
    public var showWhenInactive: Bool?
    /// Whether the minimum / maximum labels are shown alongside a progress bar / open gauge. Base default
    /// (can be overridden per size); nullable so pre-existing rows (NULL) default to visible.
    public var showMin: Bool?
    public var showMax: Bool?

    // Custom-template kind
    public var customTextTemplate: String?
    public var customGaugeTemplate: String?
    /// Optional templates rendering each customizable color as a hex string ("#RRGGBB"). One per
    /// static color picker (gauge tint, icon, text); a valid render overrides that static color on
    /// every size, an invalid render keeps it.
    public var customGaugeColorTemplate: String?
    public var customIconColorTemplate: String?
    public var customTextColorTemplate: String?

    public var sortOrder: Int

    /// Per-family customization overrides, keyed by `Family.rawValue`. Any field left nil falls back to
    /// the base value, so one config works in every size yet can be tuned per size. Optional/nullable so
    /// rows created before this column migrate cleanly.
    public var families: [String: FamilyOptions]?

    /// Whether the user opted into the "Customize" (per-size options) disclosure in the editor, so it
    /// reopens expanded. Nullable so pre-existing rows fall back to inferring it from `families`;
    /// see `showsCustomized()`.
    public var isCustomized: Bool?

    public struct FamilyOptions: Codable, Equatable {
        public var showName: Bool?
        public var showValue: Bool?
        public var showIcon: Bool?
        public var showGauge: Bool?
        /// Per-size override for whether the minimum / maximum labels are shown alongside a progress bar /
        /// open gauge; nil falls back to the base `showMin` / `showMax`.
        public var showMin: Bool?
        public var showMax: Bool?
        /// Optional endpoint label templates. These label the scale without changing its bounds.
        public var minLabelTemplate: String?
        public var maxLabelTemplate: String?
        public var gaugeMin: Double?
        public var gaugeMax: Double?
        public var gaugeAttribute: String?
        public var tint: String?
        /// Raw value of `GaugeStyle`; nil defaults to `.open`. Only meaningful for circular.
        public var gaugeStyle: String?
        /// Raw value of `CornerGaugeDisplay`; nil defaults to `.gauge`. Only meaningful for corner.
        public var cornerGaugeDisplay: String?
        /// Per-size override for the complication's text color; nil falls back to the config-wide
        /// `textColor`. Only configs saved while the color was per-size only still carry one — the
        /// editor writes the config-wide color now.
        public var textColor: String?
        /// Per-slot customization, keyed by `ComplicationSlot.rawValue`. A missing slot (or a nil
        /// field inside one) falls back to the legacy flags above and the slot defaults, so configs
        /// saved before slots existed render unchanged.
        public var slots: [String: ComplicationSlotConfig]?

        public init(
            showName: Bool? = nil,
            showValue: Bool? = nil,
            showIcon: Bool? = nil,
            showGauge: Bool? = nil,
            showMin: Bool? = nil,
            showMax: Bool? = nil,
            minLabelTemplate: String? = nil,
            maxLabelTemplate: String? = nil,
            gaugeMin: Double? = nil,
            gaugeMax: Double? = nil,
            gaugeAttribute: String? = nil,
            tint: String? = nil,
            gaugeStyle: String? = nil,
            cornerGaugeDisplay: String? = nil,
            textColor: String? = nil,
            slots: [String: ComplicationSlotConfig]? = nil
        ) {
            self.showName = showName
            self.showValue = showValue
            self.showIcon = showIcon
            self.showGauge = showGauge
            self.showMin = showMin
            self.showMax = showMax
            self.minLabelTemplate = minLabelTemplate
            self.maxLabelTemplate = maxLabelTemplate
            self.gaugeMin = gaugeMin
            self.gaugeMax = gaugeMax
            self.gaugeAttribute = gaugeAttribute
            self.tint = tint
            self.gaugeStyle = gaugeStyle
            self.cornerGaugeDisplay = cornerGaugeDisplay
            self.textColor = textColor
            self.slots = slots
        }
    }

    public enum CodingKeys: String, CodingKey {
        case id, serverId, widgetFamily, kind, name
        case entityId, entityDisplayName, iconName, iconColor, textColor
        case gaugeAttribute, valueAttribute, valuePrecision, unitOverride, gaugeMin, gaugeMax
        case showValue, showUnit, showWhenInactive, showMin, showMax
        case customTextTemplate, customGaugeTemplate, sortOrder, families, isCustomized
        case customGaugeColorTemplate, customIconColorTemplate, customTextColorTemplate
    }

    public init(
        id: String = UUID().uuidString,
        serverId: String,
        widgetFamily: Family = .circular,
        kind: Kind = .entity,
        name: String? = nil,
        entityId: String? = nil,
        entityDisplayName: String? = nil,
        iconName: String? = nil,
        iconColor: String? = nil,
        textColor: String? = nil,
        gaugeAttribute: String? = nil,
        valueAttribute: String? = nil,
        valuePrecision: Int? = nil,
        unitOverride: String? = nil,
        gaugeMin: Double? = nil,
        gaugeMax: Double? = nil,
        showValue: Bool = true,
        showUnit: Bool? = nil,
        showWhenInactive: Bool? = nil,
        showMin: Bool? = nil,
        showMax: Bool? = nil,
        customTextTemplate: String? = nil,
        customGaugeTemplate: String? = nil,
        customGaugeColorTemplate: String? = nil,
        customIconColorTemplate: String? = nil,
        customTextColorTemplate: String? = nil,
        sortOrder: Int = 0,
        families: [String: FamilyOptions]? = nil,
        isCustomized: Bool? = nil
    ) {
        self.id = id
        self.serverId = serverId
        self.widgetFamily = widgetFamily
        self.kind = kind
        self.name = name
        self.entityId = entityId
        self.entityDisplayName = entityDisplayName
        self.iconName = iconName
        self.iconColor = iconColor
        self.textColor = textColor
        self.gaugeAttribute = gaugeAttribute
        self.valueAttribute = valueAttribute
        self.valuePrecision = valuePrecision
        self.unitOverride = unitOverride
        self.gaugeMin = gaugeMin
        self.gaugeMax = gaugeMax
        self.showValue = showValue
        self.showUnit = showUnit
        self.showWhenInactive = showWhenInactive
        self.showMin = showMin
        self.showMax = showMax
        self.customTextTemplate = customTextTemplate
        self.customGaugeTemplate = customGaugeTemplate
        self.customGaugeColorTemplate = customGaugeColorTemplate
        self.customIconColorTemplate = customIconColorTemplate
        self.customTextColorTemplate = customTextColorTemplate
        self.sortOrder = sortOrder
        self.families = families
        self.isCustomized = isCustomized
    }

    /// Whether the editor's "Customize" (per-size options) disclosure should start expanded: the
    /// user's explicit choice when stored, else inferred from the presence of per-size overrides
    /// (pre-existing rows).
    public func showsCustomized() -> Bool {
        isCustomized ?? (families?.isEmpty == false)
    }

    /// Whether any customizable color is set: the static pickers (the global icon color and the
    /// per-size gauge tint / text color) or the color templates. This is what the editor's "Custom
    /// colors" toggle reads, so the toggle always describes the complication rather than a separately
    /// stored opinion about it — which is only true because turning the toggle off clears the colors
    /// (see `clearCustomColors()`).
    ///
    /// The templates count too: a template-only color setup used to read as "off", hiding the very
    /// template fields that were driving the complication's colors.
    public func usesCustomColors() -> Bool {
        if iconColor != nil || textColor != nil { return true }
        if families?.values.contains(where: { $0.tint != nil || $0.textColor != nil }) == true { return true }
        return [customGaugeColorTemplate, customIconColorTemplate, customTextColorTemplate]
            .contains { !($0 ?? "").isEmpty }
    }

    /// Clears every customizable color, so turning "Custom colors" off leaves nothing behind that would
    /// keep tinting the complication (and would read back as the toggle being on).
    public mutating func clearCustomColors() {
        iconColor = nil
        textColor = nil
        customGaugeColorTemplate = nil
        customIconColorTemplate = nil
        customTextColorTemplate = nil
        families = families?.mapValues { options in
            var options = options
            options.tint = nil
            options.textColor = nil
            return options
        }
    }

    public var displayName: String {
        name ?? entityDisplayName ?? entityId ?? "Complication"
    }

    /// The static part of the name rendered on the complication face — what the `{name}` formula
    /// token resolves to. Entity complications show the entity's name. The complication's own
    /// `name` NEVER renders on the face: it only labels the config in the iOS list and the watch
    /// gallery (see `displayName`). Template complications resolve their on-face text from the
    /// rendered "Display name" template instead, so their static face name is empty and every
    /// render surface substitutes the rendered result.
    public var faceName: String {
        switch kind {
        case .entity: return entityDisplayName ?? entityId ?? ""
        case .customTemplate: return ""
        }
    }

    // MARK: - Per-family resolution (override → family default)

    /// Whether the complication's name is shown for this family. Circular is too small for a name, so
    /// it defaults off; the other families default on.
    public func showsName(for family: Family) -> Bool {
        families?[family.rawValue]?.showName ?? (family != .circular)
    }

    public func showsValue(for family: Family) -> Bool {
        families?[family.rawValue]?.showValue ?? showValue
    }

    /// Whether the icon is shown for this family. Rectangular always leads with the icon; the compact
    /// families (circular/inline/corner) default off but can opt in.
    public func showsIcon(for family: Family) -> Bool {
        families?[family.rawValue]?.showIcon ?? (family == .rectangular)
    }

    /// Whether the minimum label is shown next to a progress bar / open gauge: per-size override, then
    /// the base value, then visible by default (so pre-existing configs are unchanged).
    public func showsMin(for family: Family) -> Bool {
        families?[family.rawValue]?.showMin ?? showMin ?? true
    }

    /// Whether the maximum label is shown next to a progress bar / open gauge: per-size override, then
    /// the base value, then visible by default (so pre-existing configs are unchanged).
    public func showsMax(for family: Family) -> Bool {
        families?[family.rawValue]?.showMax ?? showMax ?? true
    }

    /// Whether a gauge/ring should be drawn for this family.
    public func showsGauge(for family: Family) -> Bool {
        if let override = families?[family.rawValue]?.showGauge { return override }
        // Base default: a gauge is shown when a numeric range is configured.
        return gaugeMin != nil && gaugeMax != nil
    }

    /// The resolved gauge range for this family, or nil when no gauge should be drawn. Each bound
    /// resolves independently (per-size override → base) because the editor's Minimum/Maximum fields
    /// store only the bound the user edited — requiring both overrides would silently keep gauging
    /// against the base range.
    public func gaugeRange(for family: Family) -> (min: Double, max: Double)? {
        guard showsGauge(for: family) else { return nil }
        let options = families?[family.rawValue]
        guard let minValue = options?.gaugeMin ?? gaugeMin,
              let maxValue = options?.gaugeMax ?? gaugeMax,
              maxValue > minValue else { return nil }
        return (minValue, maxValue)
    }

    /// Extra templates needed for endpoint labels, deduplicated across sizes. Entity complications
    /// remain REST-state-only; templates are available with the template source.
    public var gaugeLabelTemplates: Set<String> {
        guard kind == .customTemplate else { return [] }
        return Set(
            (families ?? [:]).values.flatMap { [$0.minLabelTemplate, $0.maxLabelTemplate] }
                .compactMap { $0 }.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        )
    }

    /// Templates carried by customized slot formulas, deduplicated across sizes. Template
    /// complications only; this can include the main text template when a slot uses it.
    public var slotTemplates: Set<String> {
        guard kind == .customTemplate else { return [] }
        return Set(
            (families ?? [:]).values.flatMap { ($0.slots ?? [:]).values }
                .flatMap { $0.formula?.templates ?? [] }
                .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        )
    }

    /// Labels are independent of the gauge's numeric range, just like ClockKit's leading/trailing
    /// text areas. Missing or failed template renders leave that label empty; entity gauges retain
    /// their existing rounded numeric bounds.
    public func gaugeLabels(
        for family: Family,
        renderedTemplates: [String: String] = [:]
    ) -> (min: String?, max: String?) {
        let options = families?[family.rawValue]
        let range = gaugeRange(for: family)
        func label(template: String?, bound: Double?) -> String? {
            if kind == .customTemplate, let template,
               !template.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                guard let rendered = renderedTemplates[template], !rendered.isEmpty else { return nil }
                return rendered
            }
            return bound.map { String(format: "%.0f", $0.rounded()) }
        }
        return (
            showsMin(for: family) ? label(template: options?.minLabelTemplate, bound: range?.min) : nil,
            showsMax(for: family) ? label(template: options?.maxLabelTemplate, bound: range?.max) : nil
        )
    }

    public func gaugeAttribute(for family: Family) -> String? {
        families?[family.rawValue]?.gaugeAttribute ?? gaugeAttribute
    }

    public func cornerGaugeDisplay(for family: Family) -> CornerGaugeDisplay {
        guard family == .corner,
              let rawValue = families?[family.rawValue]?.cornerGaugeDisplay,
              let display = CornerGaugeDisplay(rawValue: rawValue) else {
            return .gauge
        }
        return display
    }

    /// Whether the entity's unit of measurement is appended to the value. Global (the value text is
    /// shared across sizes); defaults to visible when unset.
    public func showsUnit() -> Bool {
        showUnit ?? true
    }

    /// Resolves the unit for an attribute value the way the Home Assistant frontend does. The state's
    /// `unit_of_measurement` intentionally NEVER applies to an attribute — that only describes the state.
    /// Order: a sibling `<attribute>_unit` attribute (the weather pattern: `temperature` →
    /// `temperature_unit`, `pressure` → `pressure_unit`, …), then a small domain→attribute→unit map for
    /// well-known percentages / kelvin, else nil (show the raw value with no unit).
    public static func attributeUnit(
        attribute: String,
        attributes: [String: Any],
        domain: String?
    ) -> String? {
        if let sibling = attributes["\(attribute)_unit"] as? String, !sibling.isEmpty {
            return sibling
        }
        return domainAttributeUnits[domain ?? ""]?[attribute]
    }

    /// Well-known attribute units, mirroring the frontend's `DOMAIN_ATTRIBUTES_UNITS`. Only attributes
    /// whose scale is unambiguous (0–100 percentages, kelvin) are included; anything else resolves to no
    /// unit rather than risk a wrong one.
    private static let domainAttributeUnits: [String: [String: String]] = [
        "climate": ["humidity": "%", "current_humidity": "%"],
        "cover": ["current_position": "%", "current_tilt_position": "%"],
        "fan": ["percentage": "%"],
        "humidifier": ["humidity": "%", "current_humidity": "%"],
        "light": ["color_temp_kelvin": "K"],
        "vacuum": ["battery_level": "%"],
        "valve": ["current_position": "%"],
        "weather": ["humidity": "%", "cloud_coverage": "%"],
    ]

    /// Whether the complication is shown while the display is dimmed (always-on / wrist down); defaults
    /// to visible when unset.
    public func showsWhenInactive() -> Bool {
        showWhenInactive ?? true
    }

    /// Normalizes a color-template render to a "#RRGGBB" / "#RRGGBBAA" hex string, or nil when the
    /// output isn't a valid hex color. Tolerates whitespace, quotes, and a missing leading "#".
    public static func normalizedHexColor(from rendered: String) -> String? {
        var value = rendered.trimmingCharacters(in: .whitespacesAndNewlines)
        value = value.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        if value.hasPrefix("#") { value.removeFirst() }
        guard [6, 8].contains(value.count), value.allSatisfy(\.isHexDigit) else { return nil }
        return "#\(value.uppercased())"
    }

    /// The gauge style for a family (circular only); defaults to `.open`.
    public func gaugeStyle(for family: Family) -> GaugeStyle {
        families?[family.rawValue]?.gaugeStyle.flatMap(GaugeStyle.init(rawValue:)) ?? .open
    }

    public func tint(for family: Family) -> String? {
        families?[family.rawValue]?.tint ?? iconColor
    }

    /// The value/text color for a family, or nil to use the default (primary) color: the per-size
    /// override when a config still carries one, else the complication's own color.
    ///
    /// The fallback is the point. Without it a color picked while one size was selected left every
    /// other size drawing the face default — set the color on circular, add the complication to a
    /// corner slot, and it rendered white.
    public func textColor(for family: Family) -> String? {
        families?[family.rawValue]?.textColor ?? textColor
    }

    /// Sets the complication's text color, dropping the per-size overrides an older config may
    /// carry — one left behind would keep that size on its old color and make the picker a lie again.
    public mutating func setTextColor(_ hex: String?) {
        textColor = hex
        families = families?.mapValues { options in
            var options = options
            options.textColor = nil
            return options
        }
    }

    /// A slot's per-slot text color override (hex), or nil to fall back to the family's text color.
    /// Only slots that honor it in rendering (e.g. the rectangular bottom text) read this.
    public func slotColor(_ slot: ComplicationSlot, for family: Family) -> String? {
        slotConfig(slot, for: family)?.color
    }

    /// Mutable access to a family's options, creating an empty set if none exists yet.
    public func options(for family: Family) -> FamilyOptions {
        families?[family.rawValue] ?? FamilyOptions()
    }

    public mutating func setOptions(_ options: FamilyOptions, for family: Family) {
        var resolved = families ?? [:]
        resolved[family.rawValue] = options
        families = resolved
    }

    // MARK: - Slot resolution (explicit slot config → legacy flags → family defaults)

    public func slotConfig(_ slot: ComplicationSlot, for family: Family) -> ComplicationSlotConfig? {
        families?[family.rawValue]?.slots?[slot.rawValue]
    }

    public mutating func setSlotConfig(_ config: ComplicationSlotConfig, slot: ComplicationSlot, for family: Family) {
        var options = options(for: family)
        var slots = options.slots ?? [:]
        slots[slot.rawValue] = config
        options.slots = slots
        setOptions(options, for: family)
    }

    /// Whether a slot renders for a family. The legacy per-family flags are the defaults — their
    /// own fallbacks encode the family defaults (rectangular leads with icon + title, circular is
    /// value-only, …) — so configs saved before slots existed render unchanged. The slots that
    /// didn't exist before (subtitle, bottom text) start hidden.
    public func isSlotVisible(_ slot: ComplicationSlot, for family: Family) -> Bool {
        if let explicit = slotConfig(slot, for: family)?.isVisible { return explicit }
        switch slot {
        case .icon:
            return showsIcon(for: family)
        case .title:
            // Inline's single line used to be "name - value": the slot is visible when either half was.
            if family == .inline { return showsName(for: family) || showsValue(for: family) }
            return showsName(for: family)
        case .value:
            return showsValue(for: family)
        case .subtitle, .bottomText:
            return false
        }
    }

    /// The content a slot renders: the user's formula, else a default replicating the pre-slot
    /// rendering (title = name, value = formatted state / rendered text template, inline = both).
    public func formula(for slot: ComplicationSlot, family: Family) -> ComplicationFormula {
        if let explicit = slotConfig(slot, for: family)?.formula, !explicit.isEmpty { return explicit }
        return defaultFormula(for: slot, family: family)
    }

    /// The default content per slot. Entity kind uses only on-device tokens — never a template
    /// (server-side rendering is admin-only); template kind routes the value through the config's
    /// text template. Subtitle/bottom text defaults only matter once the user shows those slots.
    ///
    /// Template complications render exactly one text — the display-name template, in the value
    /// slot — so their title/subtitle default to empty: the `{name}` token resolves to the same
    /// rendered text, and defaulting the title to it would duplicate the value right above itself
    /// (while the pre-fix behavior rendered the list-only complication name, which never belongs
    /// on the face).
    public func defaultFormula(for slot: ComplicationSlot, family: Family) -> ComplicationFormula {
        let valuePart: ComplicationFormula.Part = kind == .customTemplate
            ? .template(customTextTemplate ?? "")
            : .state
        switch slot {
        case .icon:
            return ComplicationFormula(parts: [])
        case .title where family == .inline:
            // Template kind: name and value both resolve to the rendered display-name template, so
            // the single value part stands in for either legacy flag being on.
            if kind == .customTemplate {
                let showsLine = showsName(for: .inline) || showsValue(for: .inline)
                return ComplicationFormula(parts: showsLine ? [valuePart] : [])
            }
            // Inline joined name and value per the legacy flags, so name-only / value-only
            // combinations keep rendering exactly as before.
            var parts: [ComplicationFormula.Part] = []
            if showsName(for: .inline) { parts.append(.entityName) }
            if showsValue(for: .inline) {
                if !parts.isEmpty { parts.append(.text(" - ")) }
                parts.append(valuePart)
            }
            return ComplicationFormula(parts: parts)
        case .title, .subtitle:
            return ComplicationFormula(parts: kind == .customTemplate ? [] : [.entityName])
        case .value, .bottomText:
            return ComplicationFormula(parts: [valuePart])
        }
    }
}
