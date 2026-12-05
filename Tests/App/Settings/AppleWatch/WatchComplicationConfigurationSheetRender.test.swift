import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Drives the complication customization sheet through every size, both kinds of complication and
/// custom slot content, flipping its toggles and segmented pickers so their bindings run.
/// Shared state: the sheet resolves its server through `Current.servers` and its template previews
/// look their API up through `Current.api(for:)` from the main run loop.
@Suite(.sharedState)
@MainActor
struct WatchComplicationConfigurationSheetRenderTests {
    private static let customFormula = ComplicationFormula(parts: [
        .text("Now "),
        .entityName,
        .state,
        .attribute("temperature"),
        .template("{{ 1 }}"),
    ])

    private func config(kind: WatchComplicationConfig.Kind, serverId: String) -> WatchComplicationConfig {
        var config = WatchComplicationConfig(
            serverId: serverId,
            kind: kind,
            entityId: kind == .entity ? "sensor.outside" : nil,
            entityDisplayName: "Outside",
            iconName: "thermometer",
            iconColor: "#ff0000",
            textColor: "#ffffff",
            unitOverride: kind == .entity ? "°C" : nil,
            gaugeMin: 0,
            gaugeMax: 40,
            showUnit: true,
            showMin: true,
            showMax: true,
            customTextTemplate: kind == .customTemplate ? "{{ 21 }}" : nil,
            customGaugeTemplate: kind == .customTemplate ? "{{ 0.5 }}" : nil,
            customGaugeColorTemplate: kind == .customTemplate ? "{{ 'red' }}" : nil,
            customIconColorTemplate: kind == .customTemplate ? "{{ 'blue' }}" : nil,
            customTextColorTemplate: kind == .customTemplate ? "{{ 'white' }}" : nil
        )
        for family in WatchComplicationConfig.Family.allCases {
            config.setOptions(
                .init(
                    showName: true,
                    showValue: true,
                    showIcon: true,
                    showGauge: true,
                    showMin: true,
                    showMax: true,
                    minLabelTemplate: "{{ 0 }}",
                    maxLabelTemplate: "{{ 40 }}",
                    gaugeMin: 0,
                    gaugeMax: 40,
                    tint: "#00ff00",
                    gaugeStyle: "capacity",
                    cornerGaugeDisplay: "progress",
                    textColor: "#ffffff"
                ),
                for: family
            )
            for slot in ComplicationSlot.slots(for: family) {
                config.setSlotConfig(
                    ComplicationSlotConfig(isVisible: true, formula: Self.customFormula, color: "#123456"),
                    slot: slot,
                    for: family
                )
            }
        }
        return config
    }

    @Test(arguments: WatchComplicationConfig.Kind.allCases)
    func drivesEverySize(kind: WatchComplicationConfig.Kind) async throws {
        try await withServer { server in
            let viewModel = WatchComplicationBuilderEditViewModel(
                existing: config(kind: kind, serverId: server.identifier.rawValue)
            )
            viewModel.entityAttributeKeys = ["temperature", "humidity"]
            viewModel.valueIsNumeric = true
            viewModel.entityUnit = "°C"
            viewModel.useTemplateColor = kind == .customTemplate

            let driver = await SwiftUIScreenDriver.show(
                WatchComplicationConfigurationSheet(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }

            for (index, family) in WatchComplicationConfig.Family.allCases.enumerated() {
                await driver.selectSegment(index, control: 0)
                await #expect(driver.waitUntil { viewModel.config.widgetFamily == family })
                // Every other segmented picker (content, gauge style, corner display) to its other side.
                let pickers = driver.views(of: UISegmentedControl.self, in: driver.topView).count
                for control in 1 ..< max(pickers, 1) {
                    await driver.selectSegment(0, control: control)
                }
                await driver.type("12")
                await driver.toggleSwitches()
                await driver.toggleSwitches()
            }
        }
    }

    /// Default content, nothing customized: the plain state of every slot.
    @Test func rendersAFreshEntityComplication() async throws {
        try await withServer { server in
            let viewModel = WatchComplicationBuilderEditViewModel(existing: WatchComplicationConfig(
                serverId: server.identifier.rawValue,
                kind: .entity,
                entityId: "light.kitchen"
            ))
            let driver = await SwiftUIScreenDriver.show(
                WatchComplicationConfigurationSheet(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }
            for index in WatchComplicationConfig.Family.allCases.indices {
                await driver.selectSegment(index, control: 0)
                await driver.toggleSwitches()
            }
            #expect(driver.sectionCount > 1)
        }
    }

    // MARK: - Editing a slot's pills

    private typealias Builder = L10n.Watch.Complications.Builder

    /// An inline complication, whose only text slot (the title) holds custom pills.
    private func inlineViewModel(
        serverId: String,
        kind: WatchComplicationConfig.Kind = .entity,
        parts: [ComplicationFormula.Part]
    ) -> WatchComplicationBuilderEditViewModel {
        var config = WatchComplicationConfig(
            serverId: serverId,
            widgetFamily: .inline,
            kind: kind,
            entityId: kind == .entity ? "sensor.outside" : nil,
            customTextTemplate: kind == .customTemplate ? "{{ 21 }}" : nil
        )
        config.setSlotConfig(
            ComplicationSlotConfig(isVisible: true, formula: ComplicationFormula(parts: parts)),
            slot: .title,
            for: .inline
        )
        let viewModel = WatchComplicationBuilderEditViewModel(existing: config)
        viewModel.entityAttributeKeys = ["temperature"]
        return viewModel
    }

    private func titleParts(_ viewModel: WatchComplicationBuilderEditViewModel) -> [ComplicationFormula.Part]? {
        viewModel.config.slotConfig(.title, for: .inline)?.formula?.parts
    }

    /// The pills' VoiceOver actions move a pill one place left or right, and their remove buttons take
    /// it out; removing the last pill returns the slot to its default content.
    @Test func pillsMoveAndRemove() async throws {
        try await LoopbackServers.with { servers, _ in
            let viewModel = inlineViewModel(
                serverId: servers.all[0].identifier.rawValue,
                parts: [.text("Now"), .entityName, .state]
            )
            let driver = await SwiftUIScreenDriver.show(
                WatchComplicationConfigurationSheet(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }

            try await #require(driver.performAccessibilityAction(Builder.moveTokenRight))
            await #expect(driver.waitUntil { titleParts(viewModel) == [.entityName, .text("Now"), .state] })
            try await #require(driver.performAccessibilityAction(
                Builder.moveTokenLeft,
                onElementLabelled: Builder.reorderToken("Now")
            ))
            await #expect(driver.waitUntil { titleParts(viewModel) == [.text("Now"), .entityName, .state] })

            try await #require(driver.tapButton(titled: Builder.removeToken(Builder.tokenValue)))
            await #expect(driver.waitUntil { titleParts(viewModel) == [.text("Now"), .entityName] })
            try await #require(driver.tapButton(titled: Builder.removeToken(Builder.tokenEntityName)))
            try await #require(driver.tapButton(titled: Builder.removeToken("Now")))
            await #expect(driver.waitUntil { titleParts(viewModel) == nil })
        }
    }

    /// The + menu appends text, the entity name, the value and any of the entity's attributes.
    @Test func theInsertMenuAppendsPills() async throws {
        try await LoopbackServers.with { servers, _ in
            let viewModel = inlineViewModel(serverId: servers.all[0].identifier.rawValue, parts: [.state])
            let driver = await SwiftUIScreenDriver.show(
                WatchComplicationConfigurationSheet(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }

            let offered = await driver.menuItemTitles()
            #expect(!offered.contains(Builder.tokenTemplate))
            // The value source picker offers the attribute too.
            for title in ["temperature", Builder.tokenText, Builder.tokenEntityName, Builder.tokenValue] {
                try await #require(driver.selectMenuItem(title, besides: Builder.tokenEntityName))
            }
            await #expect(driver.waitUntil {
                titleParts(viewModel) == [.state, .attribute("temperature"), .text(""), .entityName, .state]
            })
        }
    }

    /// A template complication offers its template once as a pill.
    @Test func theInsertMenuOffersTheTemplateOnce() async throws {
        try await LoopbackServers.with { servers, _ in
            let viewModel = inlineViewModel(
                serverId: servers.all[0].identifier.rawValue,
                kind: .customTemplate,
                parts: [.text("Now")]
            )
            let driver = await SwiftUIScreenDriver.show(
                WatchComplicationConfigurationSheet(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }

            try await #require(driver.selectMenuItem(Builder.tokenTemplate))
            await #expect(driver.waitUntil { titleParts(viewModel) == [.text("Now"), .template("{{ 21 }}")] })
            let offered = await driver.menuItemTitles()
            #expect(!offered.contains(Builder.tokenTemplate))
        }
    }

    /// A template pill's source is edited in the template editor, and committing it there rewrites
    /// the pill.
    @Test func theTemplateEditorRewritesTheTemplatePill() async throws {
        try await LoopbackServers.with { servers, _ in
            let viewModel = inlineViewModel(
                serverId: servers.all[0].identifier.rawValue,
                kind: .customTemplate,
                parts: [.text("Now "), .template("{{ 1 }}")]
            )
            let driver = await SwiftUIScreenDriver.show(
                WatchComplicationConfigurationSheet(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }

            // The template pill is titled like the button that opens the editor, which comes after it.
            let templateTitles = await driver.accessibilityLabels().filter { $0 == Builder.tokenTemplate }.count
            for occurrence in (0 ..< templateTitles).reversed() where driver.views(of: UITextView.self).isEmpty {
                await driver.tapButton(titled: Builder.tokenTemplate, occurrence: occurrence)
                await driver.waitUntil(timeout: 2) { !driver.views(of: UITextView.self).isEmpty }
            }
            let textView = try #require(driver.views(of: UITextView.self).first)
            let coordinator = try #require(textView.delegate as? JinjaTextEditor.Coordinator)
            textView.textStorage.append(NSAttributedString(string: " + 1"))
            coordinator.textViewDidChange(textView)
            await driver.settle()
            textView.resignFirstResponder()
            try await #require(driver.tapBarButton(titled: L10n.doneLabel))

            await #expect(driver.waitUntil { titleParts(viewModel) == [.text("Now "), .template("{{ 1 }} + 1")] })
            await driver.dismissPresented()
        }
    }

    /// The bottom text's color picker writes a color of its own for that slot.
    @Test func theBottomTextColorIsStoredForItsSlot() async throws {
        try await LoopbackServers.with { servers, _ in
            var config = WatchComplicationConfig(
                serverId: servers.all[0].identifier.rawValue,
                widgetFamily: .rectangular,
                kind: .entity,
                entityId: "sensor.outside"
            )
            config.setSlotConfig(ComplicationSlotConfig(isVisible: true), slot: .bottomText, for: .rectangular)
            let viewModel = WatchComplicationBuilderEditViewModel(existing: config)
            let driver = await SwiftUIScreenDriver.show(
                WatchComplicationConfigurationSheet(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }

            let wells = driver.views(of: UIColorWell.self)
            try #require(!wells.isEmpty)
            for well in wells {
                well.selectedColor = .red
                well.sendActions(for: .valueChanged)
            }
            await driver.settle()

            let stored = viewModel.config.slotColor(.bottomText, for: .rectangular)
            #expect(stored?.uppercased().hasPrefix("#FF0000") == true, "\(String(describing: stored))")
        }
    }

    /// Pulled up to full height, the sheet floats a live preview of the selected size over its form,
    /// which reports what it finds about the entity back to the editor: without an entity yet, no
    /// unit and no attributes.
    @Test func theLargeDetentFloatsALivePreview() async throws {
        try await LoopbackServers.with { servers, _ in
            let viewModel = WatchComplicationBuilderEditViewModel(existing: WatchComplicationConfig(
                serverId: servers.all[0].identifier.rawValue,
                widgetFamily: .inline,
                kind: .entity
            ))
            viewModel.entityAttributeKeys = ["temperature"]
            viewModel.entityUnit = "°C"
            let driver = await SwiftUIScreenDriver.show(
                Color.clear.sheet(isPresented: .constant(true)) {
                    WatchComplicationConfigurationSheet(viewModel: viewModel)
                },
                inNavigationStack: false
            )
            defer { driver.close() }
            try await #require(driver.waitUntil { driver.presented?.sheetPresentationController != nil })
            let sheet = try #require(driver.presented?.sheetPresentationController)
            await driver.settle()
            #expect(viewModel.entityAttributeKeys == ["temperature"])

            sheet.selectedDetentIdentifier = .large
            sheet.delegate?.sheetPresentationControllerDidChangeSelectedDetentIdentifier?(sheet)

            await #expect(driver.waitUntil { viewModel.entityAttributeKeys.isEmpty })
            #expect(viewModel.entityUnit == nil)
            await driver.dismissPresented()
        }
    }

    private func withServer(_ body: (Server) async throws -> Void) async throws {
        let previous = Current.servers
        let servers = FakeServerManager(initial: 1)
        let server = servers.all[0]
        let api = HomeAssistantAPI(server: server)
        api.connection = HAMockConnection()
        Current.setCachedApi(api, for: server.identifier)
        Current.servers = servers
        defer {
            Current.resetAPICache(for: [server.identifier])
            Current.servers = previous
        }
        try await body(server)
    }
}
