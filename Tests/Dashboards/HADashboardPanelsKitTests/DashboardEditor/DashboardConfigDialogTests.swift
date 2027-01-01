import HADashboardKit
@testable import HADashboardPanelsKit
@testable import HADashboardRuntimeKit
import Testing

/// What the dialog of a card decides without drawing anything.
@Suite("The dialog of a card")
@MainActor
struct DashboardConfigDialogTests {
    // MARK: Tabs

    @Test func onlyACardOfAGridHasALayout() {
        #expect(
            DashboardConfigEditorTabs.kinds(form: [.config], isInGrid: true, hasVisibility: true)
                == [.config, .layout, .visibility]
        )
        #expect(
            DashboardConfigEditorTabs.kinds(form: [.config], isInGrid: false, hasVisibility: true)
                == [.config, .visibility]
        )
        #expect(DashboardConfigEditorTabs.kinds(form: [.config], isInGrid: false, hasVisibility: false) == [.config])
    }

    @Test func theExtrasComeLastAndHoldTheVisibility() {
        #expect(DashboardConfigEditorTabs.kinds(
            form: [.essentials, .extras, .appearance],
            isInGrid: true,
            hasVisibility: true
        ) == [.essentials, .appearance, .layout, .extras])
    }

    // MARK: What the pickers offer

    @Test func theStatisticsAreReadForTheirPicker() async {
        let services = DashboardConfigServices(host: DashboardEditorDemoFixtures.host())
        let sources = await services.selectorSources()
        #expect(!sources.statistics.isEmpty)
    }

    // MARK: Layout

    @Test func aWidthIsChosenInThirdsUntilItIsPrecise() {
        let limits = HADashboardGridOptions(columns: .count(6), minColumns: 4)
        let coarse = steps(["type": "tile"], limits)
        #expect(!coarse.isPrecise)
        #expect(coarse.step == 3)
        #expect(coarse.limits == 6 ... 12)
        let precise = steps(["type": "tile", "grid_options": ["columns": 5]], limits)
        #expect(precise.isPrecise)
        #expect(precise.step == 1)
        #expect(precise.limits == 4 ... 12)
        #expect(precise.canRound)
    }

    @Test func aWidthWithNoThirdInItIsAlwaysPrecise() {
        let steps = steps(["type": "tile"], HADashboardGridOptions(columns: .count(4), minColumns: 4, maxColumns: 5))
        #expect(steps.isPrecise)
        #expect(!steps.canRound)
        #expect(steps.limits == 4 ... 5)
    }

    private func steps(
        _ config: [String: HADashboardValue],
        _ defaults: HADashboardGridOptions
    ) -> DashboardConfigColumnSteps {
        DashboardConfigColumnSteps(
            draft: DashboardCardLayoutDraft(config: config, defaults: defaults),
            isPrecise: false
        )
    }

    @Test func onlyACardOfAGridSectionHasAPlace() {
        let document = DashboardDocument(raw: ["views": [
            ["type": "sections", "sections": [
                ["type": "grid", "column_span": 2, "cards": [["type": "tile"]]],
                ["cards": [["type": "tile"]]],
                ["type": "custom:section", "cards": [["type": "tile"]]],
            ]],
            ["cards": [["type": "tile"]]],
        ]])
        func place(_ path: String) -> DashboardConfigGridPlace? {
            DashboardConfigGridPlace(card: DashboardConfigPath(string: path), in: document)
        }
        #expect(place("views/0/sections/0/cards/0")?.sectionSpan == 2)
        #expect(place("views/0/sections/1/cards/0")?.sectionSpan == 1)
        #expect(place("views/0/sections/2/cards/0") == nil)
        #expect(place("views/1/cards/0") == nil)
    }

    // MARK: Performing an action (`perform-action-config.test.ts`)

    @Test func anActionGoesToTheFormOfAnAutomationAndBack() {
        let action: HADashboardValue = [
            "action": "perform-action",
            "perform_action": "light.turn_on",
            "data": ["brightness": 100],
            "target": ["entity_id": "light.kitchen"],
            "confirmation": ["text": "Sure?"],
        ]
        let service = DashboardConfigPerformAction.service(of: action)
        #expect(service == [
            "action": "light.turn_on",
            "data": ["brightness": 100],
            "target": ["entity_id": "light.kitchen"],
        ])
        #expect(DashboardConfigPerformAction.applying(service, to: action) == action)
    }

    @Test func anOlderActionIsWrittenWithTheNewKeys() {
        let action: HADashboardValue = [
            "action": "call-service",
            "service": "light.turn_on",
            "service_data": ["brightness": 100],
            "perform_action": "",
        ]
        #expect(DashboardConfigPerformAction.applying(
            DashboardConfigPerformAction.service(of: action),
            to: action
        ) == ["action": "perform-action", "perform_action": "light.turn_on", "data": ["brightness": 100]])
    }

    @Test func onlyWhatADashboardUsesIsWritten() {
        let action: HADashboardValue = ["action": "perform-action"]
        #expect(DashboardConfigPerformAction.applying(
            ["action": "light.turn_on", "metadata": [:], "target": [:], "response_variable": "result"],
            to: action
        ) == ["action": "perform-action", "perform_action": "light.turn_on"])
        #expect(
            DashboardConfigPerformAction.applying(["action": "light.turn_on", "data": [:]], to: action)
                == ["action": "perform-action", "perform_action": "light.turn_on", "data": [:]]
        )
    }
}
