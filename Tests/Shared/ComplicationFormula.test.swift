import Foundation
@testable import Shared
import Testing

struct ComplicationFormulaTests {
    // MARK: - Token string round trip

    @Test func tokenStringRoundTrip() {
        let formula = ComplicationFormula(parts: [
            .entityName,
            .text(": "),
            .state,
            .text(" ("),
            .attribute("battery_level"),
            .text(")"),
        ])
        #expect(formula.tokenString == "{name}: {value} ({attr:battery_level})")
        #expect(ComplicationFormula(tokenString: formula.tokenString) == formula)
    }

    @Test func unknownTokensStayLiteral() {
        let formula = ComplicationFormula(tokenString: "{nope} and {name")
        #expect(formula.parts == [.text("{nope} and {name")])
    }

    @Test func templateTokenAttachesSource() {
        let formula = ComplicationFormula(tokenString: "{template} kWh", templateSource: "{{ states('sensor.x') }}")
        #expect(formula.parts == [.template("{{ states('sensor.x') }}"), .text(" kWh")])
        #expect(formula.tokenString == "{template} kWh")
    }

    // MARK: - Resolver

    private func resolve(_ formula: ComplicationFormula, state: String = "21.5 °C") -> String {
        ComplicationFormulaResolver.resolve(formula, context: ComplicationFormulaContext(
            entityName: "Sala",
            formattedState: state,
            attributeValue: { $0 == "battery_level" ? "68" : nil },
            renderedTemplates: ["{{ tpl }}": "rendered"]
        ))
    }

    @Test func resolvesAllPartKinds() {
        let formula = ComplicationFormula(parts: [
            .entityName, .text(" "), .state, .text(" "), .attribute("battery_level"),
            .text(" "), .template("{{ tpl }}"),
        ])
        #expect(resolve(formula) == "Sala 21.5 °C 68 rendered")
    }

    @Test func dropsSeparatorNextToEmptyDynamicPart() {
        let formula = ComplicationFormula(parts: [.entityName, .text(" - "), .state])
        #expect(resolve(formula, state: "") == "Sala")
    }

    @Test func dropsAffixesAroundEmptyDynamicPart() {
        let formula = ComplicationFormula(parts: [.text("Battery: "), .state])
        #expect(resolve(formula, state: "") == "")
    }

    @Test func unknownAttributeResolvesEmpty() {
        let formula = ComplicationFormula(parts: [.attribute("missing"), .text("!"), .entityName])
        #expect(resolve(formula) == "Sala")
    }

    // MARK: - Slot defaults replicate the pre-slot rendering

    private var entityConfig: WatchComplicationConfig {
        WatchComplicationConfig(serverId: "server", kind: .entity, entityId: "sensor.sala")
    }

    // MARK: - Face name vs. list name

    @Test func complicationNameNeverOverridesEntityNameOnFace() {
        var config = entityConfig
        config.entityDisplayName = "Sala"
        config.name = "My list label"
        // The complication's own name only labels it in lists; the face shows the entity name.
        #expect(config.faceName == "Sala")
        #expect(config.displayName == "My list label")
    }

    @Test func entityFaceNameFallsBackToEntityId() {
        #expect(entityConfig.faceName == "sensor.sala")
    }

    @Test func templateKindFaceNameIsNeverTheComplicationName() {
        // The complication name only labels the config in lists; the template kind's on-face text
        // comes from the rendered display-name template, substituted by the render surfaces.
        let config = WatchComplicationConfig(serverId: "server", kind: .customTemplate, name: "Solar")
        #expect(config.faceName.isEmpty)
        #expect(config.displayName == "Solar")
    }

    @Test func defaultVisibilityMatchesLegacyFlags() {
        let config = entityConfig
        // Circular was value-only, rectangular led with icon + name, corner had name + value.
        #expect(config.isSlotVisible(.value, for: .circular))
        #expect(!config.isSlotVisible(.title, for: .circular))
        #expect(!config.isSlotVisible(.icon, for: .circular))
        #expect(config.isSlotVisible(.icon, for: .rectangular))
        #expect(config.isSlotVisible(.title, for: .rectangular))
        #expect(config.isSlotVisible(.value, for: .rectangular))
        #expect(!config.isSlotVisible(.subtitle, for: .rectangular))
        #expect(!config.isSlotVisible(.bottomText, for: .rectangular))
        #expect(config.isSlotVisible(.title, for: .inline))
        #expect(!config.isSlotVisible(.icon, for: .corner))
        #expect(config.isSlotVisible(.title, for: .corner))
        #expect(config.isSlotVisible(.value, for: .corner))
    }

    @Test func legacyFlagsStillDriveSlotVisibility() {
        var config = entityConfig
        config.setOptions(WatchComplicationConfig.FamilyOptions(showName: true, showIcon: true), for: .circular)
        #expect(config.isSlotVisible(.title, for: .circular))
        #expect(config.isSlotVisible(.icon, for: .circular))
    }

    @Test func explicitSlotConfigWinsOverLegacyFlags() {
        var config = entityConfig
        config.setOptions(WatchComplicationConfig.FamilyOptions(showName: true), for: .circular)
        config.setSlotConfig(ComplicationSlotConfig(isVisible: false), slot: .title, for: .circular)
        #expect(!config.isSlotVisible(.title, for: .circular))
    }

    @Test func defaultFormulasMirrorLegacyContent() {
        let config = entityConfig
        #expect(config.formula(for: .title, family: .rectangular).parts == [.entityName])
        #expect(config.formula(for: .value, family: .rectangular).parts == [.state])
        #expect(config.formula(for: .title, family: .inline).parts == [.entityName, .text(" - "), .state])
    }

    @Test func inlineDefaultFormulaHonorsLegacyFlags() {
        var config = entityConfig
        config.setOptions(WatchComplicationConfig.FamilyOptions(showValue: false), for: .inline)
        #expect(config.formula(for: .title, family: .inline).parts == [.entityName])
        config.setOptions(WatchComplicationConfig.FamilyOptions(showName: false), for: .inline)
        #expect(config.formula(for: .title, family: .inline).parts == [.state])
    }

    @Test func templateKindDefaultsRouteValueThroughTextTemplate() {
        var config = WatchComplicationConfig(serverId: "server", kind: .customTemplate)
        config.customTextTemplate = "{{ tpl }}"
        #expect(config.formula(for: .value, family: .circular).parts == [.template("{{ tpl }}")])
    }

    @Test func templateKindTitleAndSubtitleDefaultEmpty() {
        // The one text a template complication renders is the display-name template in the value
        // slot; the title/subtitle default to nothing rather than duplicating it (or worse,
        // rendering the list-only complication name).
        var config = WatchComplicationConfig(serverId: "server", kind: .customTemplate, name: "Solar")
        config.customTextTemplate = "{{ tpl }}"
        #expect(config.formula(for: .title, family: .rectangular).parts.isEmpty)
        #expect(config.formula(for: .subtitle, family: .rectangular).parts.isEmpty)
    }

    @Test func templateKindInlineDefaultIsJustTheTemplate() {
        var config = WatchComplicationConfig(serverId: "server", kind: .customTemplate, name: "Solar")
        config.customTextTemplate = "{{ tpl }}"
        #expect(config.formula(for: .title, family: .inline).parts == [.template("{{ tpl }}")])
    }

    @Test func slotTemplatesAreDeduplicatedAcrossSizesAndSkipBlankSources() {
        var config = WatchComplicationConfig(serverId: "server", kind: .customTemplate)
        config.customTextTemplate = "{{ tpl }}"
        func slot(_ source: String) -> ComplicationSlotConfig {
            ComplicationSlotConfig(formula: ComplicationFormula(parts: [.template(source), .text(" kWh")]))
        }
        config.setSlotConfig(slot("{{ a }}"), slot: .value, for: .circular)
        config.setSlotConfig(slot("{{ a }}"), slot: .title, for: .rectangular)
        config.setSlotConfig(slot("{{ b }}"), slot: .bottomText, for: .rectangular)
        config.setSlotConfig(slot(" "), slot: .subtitle, for: .rectangular)
        #expect(config.slotTemplates == ["{{ a }}", "{{ b }}"])

        var entity = config
        entity.kind = .entity
        #expect(entity.slotTemplates.isEmpty)
    }

    @Test func customFormulaSurvivesCodableRoundTrip() throws {
        var config = entityConfig
        config.setSlotConfig(
            ComplicationSlotConfig(
                isVisible: true,
                formula: ComplicationFormula(parts: [.entityName, .text(" • "), .attribute("battery_level")])
            ),
            slot: .subtitle,
            for: .rectangular
        )
        let decoded = try JSONDecoder().decode(
            WatchComplicationConfig.self,
            from: JSONEncoder().encode(config)
        )
        #expect(decoded.slotConfig(.subtitle, for: .rectangular) == config.slotConfig(.subtitle, for: .rectangular))
        #expect(decoded.isSlotVisible(.subtitle, for: .rectangular))
    }
}
