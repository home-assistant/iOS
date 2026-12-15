import Foundation
@testable import Shared
import Testing

struct ComplicationRenderContextTests {
    private func templateConfig(template: String? = "{{ tpl }}") -> WatchComplicationConfig {
        WatchComplicationConfig(
            serverId: "server",
            kind: .customTemplate,
            name: "Solar",
            customTextTemplate: template
        )
    }

    @Test func gaugeEndpointsFollowTheConfiguredRange() {
        var config = templateConfig()
        config.gaugeMin = 0
        config.gaugeMax = 100
        config.showMin = false
        let context = ComplicationRenderContext(config: config, value: "40", fraction: 0.4, iconImage: nil)

        #expect(context.showsMin == false)
        #expect(context.showsMax)
        #expect(context.range?.min == 0)
        #expect(context.range?.max == 100)
        #expect(context.label(2.6) == "3")
        #expect(context.label(-0.4) == "0")
    }

    // MARK: - Template value resolution

    @Test func valueSlotResolvesRenderedDisplayNameTemplate() {
        let context = ComplicationRenderContext(
            config: templateConfig(),
            value: "42 W",
            fraction: nil,
            iconImage: nil,
            renderedTemplates: ["{{ tpl }}": "42 W"]
        )
        #expect(context.valueText == "42 W")
    }

    @Test func valueSlotResolvesEmptyWithoutRenderedTemplates() {
        // The default value formula routes through the text template, so a caller that forgets the
        // rendered lookup would leave the face showing only the complication name.
        let context = ComplicationRenderContext(
            config: templateConfig(),
            value: "42 W",
            fraction: nil,
            iconImage: nil
        )
        #expect(context.valueText.isEmpty)
    }

    @Test func mockTemplateKindShowsSampleValueBeforeTemplateIsTyped() {
        let context = ComplicationRenderContext.mock(config: templateConfig(template: nil), family: .circular)
        #expect(context.valueText == "72%")
    }

    @Test func mockTemplateKindShowsSampleValueForTypedTemplate() {
        // Circular: its icon slot defaults to hidden, so the mock never rasterizes an icon — this
        // target has no app host, and the icon font isn't available to load.
        let context = ComplicationRenderContext.mock(config: templateConfig(), family: .circular)
        #expect(context.valueText == "72%")
    }

    @Test func templateKindTitleRendersNothingByDefault() {
        // The complication name only labels the config in lists — the face's title slot defaults to
        // empty for template complications instead of rendering it.
        let context = ComplicationRenderContext(
            config: templateConfig(),
            value: "42 W",
            fraction: nil,
            iconImage: nil,
            renderedTemplates: ["{{ tpl }}": "42 W"]
        )
        #expect(context.titleText.isEmpty)
    }

    @Test func nameTokenResolvesRenderedDisplayNameForTemplateKind() {
        var config = templateConfig()
        config.setSlotConfig(
            ComplicationSlotConfig(isVisible: true, formula: ComplicationFormula(parts: [.entityName])),
            slot: .title,
            for: .circular
        )
        let context = ComplicationRenderContext(
            config: config,
            value: "42 W",
            fraction: nil,
            iconImage: nil,
            renderedTemplates: ["{{ tpl }}": "42 W"]
        )
        #expect(context.titleText == "42 W")
    }

    // MARK: - Icon placeholder

    // The placeholder-icon rendering test lives in the app-hosted Tests-App target
    // (`ComplicationPlaceholderIcon.test.swift`): rasterizing the glyph needs the Material Design
    // icon font, which this hostless target cannot load.

    @Test func hiddenIconSlotRendersNoIcon() {
        // Circular hides the icon by default; no placeholder may leak in while the slot is off.
        #expect(ComplicationRenderContext.icon(for: templateConfig(), family: .circular) == nil)
    }
}
