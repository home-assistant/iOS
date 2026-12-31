import XCTest

/// Drives every widget the app offers against a real Home Assistant, the way a person uses them: added
/// from the gallery, set up in its editor, and tapped wherever it can be tapped, with what the server
/// then holds and what the app then shows as the proof that the tap did its job.
///
/// The entities are the fixture's own (`.github/e2e/homeassistant/configuration.yaml`), each keeping
/// whatever state it is given.
final class WidgetsE2ETests: XCTestCase {
    private enum Entity {
        static let light = "light.e2e_light"
        static let `switch` = "switch.e2e_switch"
        static let helper = "input_boolean.e2e_helper"
        static let fan = "fan.e2e_fan"
        static let cover = "cover.e2e_cover"
        static let button = "input_button.e2e_button"
        static let sceneTarget = "input_boolean.e2e_scene_target"
        static let script = "script.e2e_script"
        static let scriptRuns = "counter.e2e_script_runs"
        static let automationRuns = "counter.e2e_automation_runs"
        static let todoList = "todo.shopping_list"
        static let calendar = "calendar.e2e_calendar"
    }

    /// The statistic the energy dashboard is given as the home's grid consumption.
    private static let gridStatistic = "e2e:grid_consumption"

    /// The scheme of the links the app opens. The flows run a Debug build, which has its own.
    private static let scheme = "homeassistant-dev"

    /// The to-do list's name. It is a translated one, and a Home Assistant installed from its
    /// repository has no translations: there the list goes by its entity ID, in the app as elsewhere.
    private lazy var todoListName: String = {
        let state = server.get("api/states/\(Entity.todoList)") as? [String: Any]
        return (state?["attributes"] as? [String: Any])?["friendly_name"] as? String ?? Entity.todoList
    }()

    /// The server's name, which the app lists it under.
    private lazy var serverName = (server.get("api/config") as? [String: Any])?["location_name"] as? String ?? ""

    private var app: XCUIApplication!
    private var flow: E2EFlow!
    private let system = E2ESpringboard()
    private let server = E2EHomeAssistantAPI()

    /// Every test continues on the simulator, and the server, the first one set up.
    private static var isSetUp = false

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = E2EFlow.launchArguments + ["-E2E_SHARE_CONFIGURATION", "YES"]
        flow = E2EFlow(app: app)

        if !Self.isSetUp {
            // Before the app first loads the server: it stores the calendars it finds then, and the
            // server keeps for a day the first answer it gives about which entities are used most.
            prepareServer()
        }
        app.launch()
        if !Self.isSetUp, app.buttons[.onboardingWelcomeContinue].waitForExistence(timeout: E2EFlow.Timeout.optional) {
            flow.onboard()
        }
        // Loading the frontend is also what has the app store the entities the widget editors offer.
        flow.waitForFrontend("frontend")
        if !Self.isSetUp {
            // The widget extension may have been started before the app stored the configuration it
            // shares with it, and would then refresh the server's token as another client.
            XCUIApplication(bundleIdentifier: E2ESpringboard.widgetExtension).terminate()
        }
        Self.isSetUp = true
        system.removeWidgets()
    }

    // MARK: - Home Screen

    func test01CommonControls() {
        turnOff(Entity.light)
        let widget = system.addWidget("Common Controls", size: .medium)
        wait(for: tile("E2E Light", state: "Off", in: widget), "most used entity's tile")

        icon("E2E Light", in: widget).tap()
        XCTAssertTrue(server.waitForState(of: Entity.light, toBe: "on", timeout: E2EFlow.Timeout.screen))
        wait(for: tile("E2E Light", state: "On", in: widget), "light tile, on")

        tile("E2E Light", state: "On", in: widget).tap()
        wait(for: moreInfoDialog("E2E Light"), "light's more info dialog")
        XCUIDevice.shared.press(.home)

        system.editWidget()
        system.setSwitch("Show last update time", on: false)
        system.setSwitch("Show states", on: false)
        system.add("Light", to: "Exclude domains")
        system.closeWidgetEditor()
        wait(for: icon("E2E Switch", in: widget), "switch tile")
        XCTAssertFalse(icon("E2E Light", in: widget).exists, "The excluded domain is still shown")
        XCTAssertFalse(widget.buttons["Refresh widget"].exists, "The last update time is still shown")
    }

    func test02Entities() {
        turnOff(Entity.light)
        let widget = system.addWidget("Entities", size: .medium)
        wait(for: widget.staticTexts["Edit the widget to choose entities."], "empty Entities widget")

        system.editWidget()
        system.add("E2E Light", to: "Entities")
        system.add("E2E Sensor", to: "Entities")
        system.closeWidgetEditor()
        wait(for: tile("E2E Light", state: "Off", in: widget), "light tile")
        wait(for: tile("E2E Sensor", state: "42.5 %", in: widget), "sensor tile")

        // The icon toggles the entity, and the tile follows.
        icon("E2E Light", in: widget).tap()
        XCTAssertTrue(server.waitForState(of: Entity.light, toBe: "on", timeout: E2EFlow.Timeout.screen))
        wait(for: tile("E2E Light", state: "On", in: widget), "light tile, on")
        icon("E2E Light", in: widget).tap()
        XCTAssertTrue(server.waitForState(of: Entity.light, toBe: "off", timeout: E2EFlow.Timeout.screen))
        wait(for: tile("E2E Light", state: "Off", in: widget), "light tile, off")

        // Refreshing reads what changed on the server meanwhile.
        server.callService("light", "turn_on", ["entity_id": Entity.light])
        system.tap(widget.buttons["Refresh widget"], "refresh button")
        wait(for: tile("E2E Light", state: "On", in: widget), "refreshed light tile")

        // The rest of a tile opens the entity in the app, as does all of a tile with nothing to run.
        tile("E2E Light", state: "On", in: widget).tap()
        wait(for: moreInfoDialog("E2E Light"), "light's more info dialog")
        XCUIDevice.shared.press(.home)
        tile("E2E Sensor", state: "42.5 %", in: widget).tap()
        wait(for: moreInfoDialog("E2E Sensor"), "sensor's more info dialog")
        XCUIDevice.shared.press(.home)

        system.editWidget()
        system.setSwitch("Show last update time", on: false)
        system.closeWidgetEditor()
        XCTAssertTrue(
            widget.buttons["Refresh widget"].waitForNonExistence(timeout: E2EFlow.Timeout.screen),
            "The last update time is still shown"
        )
    }

    func test03Areas() {
        // The small widget holds two areas a page, which leaves the fixture's third for a second one.
        var widget = system.addWidget("Areas", size: .small)
        wait(for: widget.buttons["Living Room"], "first page of areas")
        XCTAssertFalse(widget.buttons["Bedroom"].exists, "The third area is on the first page")
        system.tap(widget.buttons["More areas"], "next page arrow")
        wait(for: widget.buttons["Bedroom"], "second page of areas")
        system.tap(widget.buttons["Previous areas"], "previous page arrow")
        wait(for: widget.buttons["Living Room"], "first page of areas again")

        widget.buttons["Living Room"].tap()
        wait(for: areaPage("Living Room"), "Living Room in the frontend")

        system.removeWidgets()
        widget = system.addWidget("Areas", size: .medium)
        system.tap(widget.buttons["Kitchen"], "Kitchen tile")
        wait(for: areaPage("Kitchen"), "Kitchen in the frontend")
    }

    func test04Energy() {
        importGridConsumption(2.5)
        let widget = system.addWidget("Energy", size: .medium)
        wait(for: widget.staticTexts["2.5"], "today's grid consumption")
        XCTAssertTrue(widget.staticTexts["kWh"].exists)
        XCTAssertTrue(widget.staticTexts["Grid"].exists)

        importGridConsumption(3.5)
        system.tap(widget.buttons.matching(identifier: "Refresh Energy").firstMatch, "refresh button")
        wait(for: widget.staticTexts["3.5"], "refreshed grid consumption")

        system.editWidget()
        system.choose("This week", for: "Period")
        system.choose("Consumption", for: "Source")
        system.closeWidgetEditor()
        wait(
            for: widget.buttons.matching(NSPredicate(format: "label == 'Refresh Energy' AND value == 'This week'"))
                .firstMatch,
            "chosen period"
        )

        widget.staticTexts["kWh"].tap()
        wait(for: frontendPage("Energy"), "energy dashboard")
    }

    func test05Calendar() {
        clearCalendar()
        addEvent("E2E Meeting", inHours: 1)
        let widget = system.addWidget("Calendar", size: .medium)
        let event = widget.buttons.matching(NSPredicate(format: "label BEGINSWITH 'E2E Meeting'")).firstMatch
        wait(for: event, "upcoming event")

        addEvent("E2E Dinner", inHours: 2)
        system.tap(widget.buttons["Refresh Calendar"], "refresh button")
        wait(for: widget.buttons.matching(NSPredicate(format: "label BEGINSWITH 'E2E Dinner'")).firstMatch, "new event")

        system.editWidget()
        system.add("E2E Calendar", to: "Calendars")
        system.setSwitch("Show calendar name", on: true)
        system.closeWidgetEditor()
        wait(
            for: widget.staticTexts.matching(NSPredicate(format: "label CONTAINS 'E2E Calendar'")).firstMatch,
            "calendar's name"
        )

        event.tap()
        wait(for: frontendPage("Calendar"), "calendar in the frontend")
    }

    func test06OpenPage() {
        let widget = system.addWidget("Open Page", size: .medium)
        wait(for: widget.buttons["Map"], "Map page among every page")
        XCTAssertTrue(widget.buttons["Overview"].firstMatch.exists)

        system.editWidget()
        system.add("Map", to: "Pages")
        system.closeWidgetEditor()
        XCTAssertTrue(
            widget.buttons["Overview"].firstMatch.waitForNonExistence(timeout: E2EFlow.Timeout.screen),
            "Pages that were not chosen are still shown"
        )

        system.tap(widget.buttons["Map"], "Map page")
        wait(for: frontendPage("Map"), "Map page in the frontend")
    }

    func test07CustomTiles() {
        turnOff(Entity.light)
        turnOff(Entity.switch)
        turnOff(Entity.helper)
        let runs = scriptRuns()

        // With no widget built yet, the Custom widget links to where they are built in the app.
        let widget = system.addWidget("Custom widget", size: .medium)
        resetCustomWidgets()
        system.tap(widget.buttons["Create widget"], "Create widget link")
        buildCustomWidget(named: "E2E Tiles") {
            addItem("E2E Light", Entity.light)
            addItem("E2E Switch", Entity.switch) {
                chooseBehavior("Turn on", for: "Icon tap behavior")
                chooseBehavior("Turn off", for: "Tap behavior")
            }
            addItem("E2E Helper", Entity.helper) {
                chooseBehavior("Run Script", for: "Tap behavior")
                pick("E2E Script", for: "Script", searching: nil)
                turnOn(app.switches["Require confirmation"].firstMatch, "confirmation switch")
            }
            addItem("E2E Script", Entity.script) {
                chooseBehavior("Nothing", for: "Tap behavior")
            }
        }
        XCUIDevice.shared.press(.home)
        wait(for: tile("E2E Light", state: "Off", in: widget), "light tile")

        // Left on their defaults, an icon toggles its entity and the rest of its tile opens it.
        tap(
            icon("E2E Light", in: widget),
            until: { self.server.state(of: Entity.light) == "on" },
            "The light is not on"
        )
        wait(for: tile("E2E Light", state: "On", in: widget), "light tile, on")
        tile("E2E Light", state: "On", in: widget).tap()
        wait(for: moreInfoDialog("E2E Light"), "light's more info dialog")
        XCUIDevice.shared.press(.home)

        // Each half of a tile does what it was told to instead.
        icon("E2E Switch", in: widget).tap()
        XCTAssertTrue(server.waitForState(of: Entity.switch, toBe: "on", timeout: E2EFlow.Timeout.screen))
        wait(for: tile("E2E Switch", state: "On", in: widget), "switch tile, on")
        tile("E2E Switch", state: "On", in: widget).tap()
        XCTAssertTrue(server.waitForState(of: Entity.switch, toBe: "off", timeout: E2EFlow.Timeout.screen))
        wait(for: tile("E2E Switch", state: "Off", in: widget), "switch tile, off")

        // A tile that asks first does nothing until the question is answered, and nothing on a no.
        // The question's two answers are a cross and a check mark, which read as what the symbols are named.
        let decline = widget.buttons["Close"]
        let confirm = widget.buttons["Selected"]
        icon("E2E Helper", in: widget).tap()
        wait(for: widget.staticTexts["Are you sure?"], "confirmation")
        system.tap(decline, "confirmation's no")
        wait(for: tile("E2E Helper", state: "Off", in: widget), "helper tile after declining")
        XCTAssertEqual(server.state(of: Entity.helper), "off")
        icon("E2E Helper", in: widget).tap()
        system.tap(confirm, "confirmation's yes")
        XCTAssertTrue(server.waitForState(of: Entity.helper, toBe: "on", timeout: E2EFlow.Timeout.screen))
        wait(for: tile("E2E Helper", state: "On", in: widget), "helper tile after confirming")
        tile("E2E Helper", state: "On", in: widget).tap()
        system.tap(confirm, "confirmation's yes for the rest of the tile")
        XCTAssertTrue(server.waitForState(of: Entity.scriptRuns, toBe: "\(runs + 1)", timeout: E2EFlow.Timeout.screen))
        XCTAssertTrue(confirm.waitForNonExistence(timeout: E2EFlow.Timeout.screen), "The confirmation stayed up")

        // A script's icon runs it, and a tile told to do nothing does nothing.
        icon("E2E Script", in: widget).tap()
        XCTAssertTrue(server.waitForState(of: Entity.scriptRuns, toBe: "\(runs + 2)", timeout: E2EFlow.Timeout.screen))
        waitForRedraw()
        rest(of: "E2E Script", in: widget).tap()
        RunLoop.current.run(until: Date().addingTimeInterval(E2EFlow.Timeout.optional))
        XCTAssertEqual(scriptRuns(), runs + 2)
        XCTAssertNotEqual(app.state, .runningForeground, "A tile told to do nothing opened the app")
    }

    func test08CustomLinks() {
        let runs = scriptRuns()
        openWidgetBuilder()
        buildCustomWidget(named: "E2E Links") {
            addItem("E2E Cover", Entity.cover) {
                chooseBehavior("Navigate", for: "Icon tap behavior")
                enter("/map", in: "e.g. /lovelace/cameras")
                chooseBehavior("URL", for: "Tap behavior")
                enter("\(Self.scheme)://navigate/energy", in: "e.g. https://www.home-assistant.io")
            }
            addItem("E2E Fan", Entity.fan) {
                chooseBehavior("Perform action", for: "Icon tap behavior")
                pick("E2E Script", for: "Action", searching: Entity.script)
                chooseBehavior("Assist", for: "Tap behavior")
                pick("Preferred", for: "Pipeline", searching: nil)
                control(of: "Start listening", .switch).tap()
            }
        }

        let widget = system.addWidget("Custom widget", size: .medium)
        system.editWidget()
        system.choose("E2E Links", for: "Widget")
        system.setSwitch("Show states", on: false)
        system.setSwitch("Show last update time", on: true)
        system.closeWidgetEditor()
        wait(for: icon("E2E Fan", in: widget), "fan tile")
        XCTAssertTrue(widget.buttons["Refresh widget"].exists, "The last update time is not shown")

        icon("E2E Cover", in: widget).tap()
        wait(for: frontendPage("Map"), "Map page in the frontend")
        XCUIDevice.shared.press(.home)
        rest(of: "E2E Cover", in: widget).tap()
        wait(for: frontendPage("Energy"), "page the URL leads to")
        XCUIDevice.shared.press(.home)

        tap(icon("E2E Fan", in: widget), until: { self.scriptRuns() > runs }, "The action was not performed")
        waitForRedraw()
        rest(of: "E2E Fan", in: widget).tap()
        wait(for: app.navigationBars["Assist"], "Assist in the app")
    }

    func test09TodoList() {
        setTodoItems(["E2E Milk", "E2E Bread"])
        let widget = system.addWidget("To-do List", size: .medium)
        wait(for: widget.staticTexts[todoListName], "list's name")
        wait(for: widget.switches["E2E Milk"], "first item")
        XCTAssertTrue(widget.switches["E2E Bread"].exists)

        // Checking an item completes it on the server, and it leaves the widget.
        widget.switches["E2E Milk"].tap()
        XCTAssertTrue(
            widget.switches["E2E Milk"].waitForNonExistence(timeout: E2EFlow.Timeout.screen),
            "The completed item is still listed"
        )
        XCTAssertEqual(todoItems(), ["E2E Bread"])

        server.callService("todo", "add_item", ["entity_id": Entity.todoList, "item": "E2E Eggs"])
        system.tap(widget.buttons["Refresh"], "refresh button")
        wait(for: widget.switches["E2E Eggs"], "item added on the server")

        system.editWidget()
        system.choose(serverName, for: "Server")
        system.choose(todoListName, for: "List")
        system.closeWidgetEditor()
        wait(for: widget.switches["E2E Bread"], "chosen list's items")

        // An item opens its list in the app, and so does the plus, for adding one.
        widget.buttons["E2E Bread"].tap()
        wait(for: frontendPage("To-do lists"), "to-do list in the frontend")
        showFrontendAgain()
        system.tap(widget.buttons["Add"], "add button")
        wait(for: frontendPage("To-do lists"), "to-do list in the frontend, to add an item")
    }

    func test10Assist() {
        // Left alone, the widget opens Assist on the server's preferred pipeline, listening.
        let widget = system.addWidget("Assist", size: .medium)
        system.tap(widget.buttons["Preferred"], "preferred pipeline's tile")
        waitForAssistListening()

        // The pipelines the editor offers are the ones the app stored when Assist first opened.
        system.editWidget()
        system.add("Home Assistant", to: "Pipelines")
        system.setSwitch("With voice", on: false)
        system.closeWidgetEditor()
        showFrontendAgain()
        system.tap(widget.buttons["Home Assistant"], "chosen pipeline's tile")
        wait(for: app.navigationBars["Assist"], "Assist in the app")
    }

    func test11Gauge() {
        let runs = scriptRuns()
        let widget = system.addWidget("Gauge", size: .small)
        wait(for: widget.staticTexts["67%"], "sample gauge")

        system.editWidget()
        system.choose("E2E Sensor", for: "Entity")
        system.setSwitch("Run Script", on: true)
        system.choose("E2E Script", for: "Script")
        system.closeWidgetEditor()
        wait(for: widget.staticTexts["42.5 %"], "sensor's value")

        tap(widget, until: { self.scriptRuns() > runs }, "The gauge did not run its script")
    }

    func test12Sensors() {
        let widget = system.addWidget("Sensors", size: .medium)
        wait(for: widget.staticTexts["No Sensors Configured"], "empty Sensors widget")

        system.editWidget()
        system.add("E2E Sensor", to: "Choose Sensor")
        system.closeWidgetEditor()
        wait(for: widget.staticTexts["42.5 %"], "sensor's value")
        XCTAssertTrue(widget.staticTexts["E2E Sensor"].exists)

        widget.staticTexts["E2E Sensor"].tap()
        wait(for: moreInfoDialog("E2E Sensor"), "sensor's more info dialog")
    }

    func test13Scripts() {
        // Left alone, the widget offers the scripts it finds, and says so when it has run one.
        var runs = scriptRuns()
        let widget = system.addWidget("Scripts", size: .medium)
        let script = widget.buttons["E2E Script"]
        wait(for: script, "script tile")
        tap(script, until: { self.scriptRuns() > runs }, "The script did not run")
        system.showLockScreen()
        // A notification this recent reads "now" where it later reads how long ago it was posted.
        let notification = system.springboard.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS 'Script \"E2E Script\" executed.' AND label CONTAINS ', now, '")
        ).firstMatch
        wait(for: notification, "notification of the script having run")

        runs = scriptRuns()
        system.editWidget()
        system.add("E2E Script", to: "Scripts")
        system.setSwitch("Notify when run", on: false)
        system.closeWidgetEditor()
        tap(script, until: { self.scriptRuns() > runs }, "The chosen script did not run")
    }

    /// What every entity tile does when left on its defaults is set once, where custom widgets are built.
    func test14EntityTileDefaults() {
        turnOff(Entity.light)
        openWidgetBuilder()
        chooseBehavior("Toggle", for: "Tap behavior")
        addTeardownBlock {
            self.openWidgetBuilder()
            self.chooseBehavior("Default", for: "Tap behavior")
        }

        let widget = system.addWidget("Entities", size: .medium)
        system.editWidget()
        system.add("E2E Light", to: "Entities")
        system.closeWidgetEditor()
        let name = widget.staticTexts["E2E Light"]
        wait(for: name, "light tile")

        // The rest of the tile now toggles the light, where it used to open it in the app.
        tap(name, until: { self.server.state(of: Entity.light) == "on" }, "The tile did not toggle the light")
        XCTAssertNotEqual(app.state, .runningForeground, "The tile opened the app")
    }

    /// The card is the fixture's own (`.github/e2e/homeassistant/e2e_plan.yaml`): an icon for the
    /// light, the switch and the cover, each told by the card to toggle on a tap.
    func test15PictureElements() {
        turnOff(Entity.light)
        turnOff(Entity.switch)
        server.callService("cover", "close_cover", ["entity_id": Entity.cover])

        let widget = system.addWidget("Picture elements", size: .medium)
        wait(for: widget.staticTexts["Edit the widget to choose a picture elements card."], "request for a card")
        system.editWidget()
        // The menu names a card with the dashboard it is on after its title.
        system.choose("Ground floor, E2E Plan", for: "Card")
        system.closeWidgetEditor()
        let light = icon("E2E Light", in: widget)
        wait(for: light, "light's icon")

        // Lights and switches are toggled where they are, each by its own icon.
        tap(light, until: { self.server.state(of: Entity.light) == "on" }, "The light is not on")
        XCTAssertEqual(server.state(of: Entity.switch), "off")
        waitForRedraw()
        tap(
            icon("E2E Switch", in: widget),
            until: { self.server.state(of: Entity.switch) == "on" },
            "The switch is not on"
        )
        XCTAssertEqual(server.state(of: Entity.light), "on")
        waitForRedraw()
        tap(
            icon("E2E Light", in: widget),
            until: { self.server.state(of: Entity.light) == "off" },
            "The light is not off"
        )
        XCTAssertNotEqual(app.state, .runningForeground, "Toggling opened the app")

        // A light switched somewhere else is not on the picture until the widget reads the states
        // again, which the time in its corner has it do at once.
        waitForRedraw()
        server.callService("light", "turn_on", ["entity_id": Entity.light])
        tap(
            widget.buttons["Refresh widget"],
            until: { self.icon("E2E Light", in: widget).value as? String == "On" },
            "Reloading did not show the light on"
        )
        XCTAssertNotEqual(app.state, .runningForeground, "Reloading opened the app")

        // An icon asks for the opposite of what the widget shows. A light switched off somewhere else
        // is still shown on, so its icon asks for it to be off: it stays off, and the widget follows.
        waitForRedraw()
        turnOff(Entity.light)
        icon("E2E Light", in: widget).tap()
        waitForValue("Off", of: icon("E2E Light", in: widget), "light's icon after a tap on a state out of date")
        XCTAssertEqual(server.state(of: Entity.light), "off")

        // Anything else opens in the app instead, whatever the card does with it in the frontend.
        waitForRedraw()
        widget.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "E2E Cover")).firstMatch.tap()
        wait(for: moreInfoDialog("E2E Cover"), "cover's more info dialog")
        XCTAssertEqual(server.state(of: Entity.cover), "closed")
    }

    // MARK: - Lock Screen

    func test20LockScreenWidgetsThatRun() {
        system.editLockScreen()
        system.removeLockScreenWidgets()
        system.addLockScreenWidget("Details", shape: .rectangular)
        system.addLockScreenWidget("Gauge", shape: .circular)
        system.addLockScreenWidget("Scripts", shape: .circular)

        system.editLockScreenWidget("WidgetDetails")
        system.choose("E2E Sensor", for: "Entity")
        system.setSwitch("Run Script (only in rectangular family)", on: true)
        system.choose("E2E Script", for: "Script")
        system.closeLockScreenWidgetEditor()

        system.editLockScreenWidget("WidgetGauge")
        system.choose("E2E Sensor", for: "Entity")
        system.setSwitch("Run Script", on: true)
        system.choose("E2E Script", for: "Script")
        system.closeLockScreenWidgetEditor()
        system.finishEditingLockScreen()

        let details = system.lockScreenWidget("WidgetDetails")
        wait(for: details.staticTexts["E2E Sensor"], "sensor's name on the Lock Screen")
        XCTAssertTrue(details.staticTexts["42.5 %"].exists)
        let gauge = system.lockScreenWidget("WidgetGauge")
        wait(for: gauge.staticTexts["42.5 %"].firstMatch, "sensor's value on the Lock Screen gauge")

        for (widget, name) in [
            (details, "Details"),
            (gauge, "Gauge"),
            (system.lockScreenWidget("WidgetScripts"), "Scripts"),
        ] {
            let runs = scriptRuns()
            tap(widget, until: { self.scriptRuns() > runs }, "The \(name) widget did not run its script")
        }

        system.editLockScreen()
        system.removeLockScreenWidgets()
        system.finishEditingLockScreen()
    }

    func test21LockScreenWidgetsThatOpenTheApp() {
        importGridConsumption(2.5)
        system.editLockScreen()
        system.removeLockScreenWidgets()
        system.addLockScreenWidget("Energy", shape: .rectangular)
        system.addLockScreenWidget("Open Page", shape: .circular)
        system.addLockScreenWidget("Assist", shape: .circular)
        system.setInlineLockScreenWidget("Details")
        system.editInlineLockScreenWidget()
        system.choose("E2E Sensor", for: "Entity")
        system.closeLockScreenWidgetEditor()
        system.finishEditingLockScreen()

        let energy = system.lockScreenWidget("energy")
        wait(for: energy.staticTexts["2.5"], "grid consumption on the Lock Screen")
        let details = system.inlineLockScreenWidget("WidgetDetails")
        let sensor = details.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'E2E Sensor'")).firstMatch
        wait(for: sensor, "sensor above the clock")
        energy.tap()
        wait(for: frontendPage("Energy"), "energy dashboard")

        // Left alone, the Open Page widget opens the first page there is, and Assist listens.
        showFrontendAgain()
        system.showLockScreen()
        system.lockScreenWidget("WidgetOpenPage").tap()
        wait(for: frontendPage("Overview"), "first page in the frontend")

        system.showLockScreen()
        system.lockScreenWidget("WidgetAssist").tap()
        waitForAssistListening()

        system.editLockScreen()
        system.removeLockScreenWidgets()
        system.setInlineLockScreenWidget(nil)
        system.finishEditingLockScreen()
    }

    func test22LockScreenEnergy() {
        importGridConsumption(2.5)
        system.editLockScreen()
        system.removeLockScreenWidgets()
        system.addLockScreenWidget("Energy", shape: .circular)
        system.setInlineLockScreenWidget("Energy")
        system.finishEditingLockScreen()

        let round = system.lockScreenWidget("energy")
        let inline = system.inlineLockScreenWidget("energy")
        let consumption = NSPredicate(format: "label CONTAINS '2.5'")
        wait(for: round.staticTexts.matching(consumption).firstMatch, "grid consumption in the round widget")
        wait(for: inline.staticTexts.matching(consumption).firstMatch, "grid consumption above the clock")

        round.tap()
        wait(for: frontendPage("Energy"), "energy dashboard")
        showFrontendAgain()
        system.showLockScreen()
        inline.tap()
        wait(for: frontendPage("Energy"), "energy dashboard, from above the clock")

        system.editLockScreen()
        system.removeLockScreenWidgets()
        system.setInlineLockScreenWidget(nil)
        system.finishEditingLockScreen()
    }

    // MARK: - Control Center

    func test30ControlsThatToggle() {
        system.removeControls()
        for control in [
            (
                kind: "controlLight",
                parameter: "Light",
                name: "E2E Light",
                entity: Entity.light,
                states: ["on", "off"],
                values: ["On", "Off"]
            ),
            (
                kind: "controlSwitch",
                parameter: "Switch",
                name: "E2E Switch",
                entity: Entity.switch,
                states: ["on", "off"],
                values: ["On", "Off"]
            ),
            (
                kind: "controlFan",
                parameter: "Fan",
                name: "E2E Fan",
                entity: Entity.fan,
                states: ["on", "off"],
                values: ["On", "Off"]
            ),
            (
                kind: "controlCover",
                parameter: "Cover",
                name: "E2E Cover",
                entity: Entity.cover,
                states: ["open", "closed"],
                values: ["Open", "Closed"]
            ),
        ] {
            let domain = String(control.entity.prefix { $0 != "." })
            server.callService(domain, domain == "cover" ? "close_cover" : "turn_off", ["entity_id": control.entity])
            system.addControl(control.kind) {
                system.choose(control.name, for: control.parameter)
            }
            let element = system.control(control.kind)
            XCTAssertEqual(element.label, control.name)
            waitForValue(control.values[1], of: element, "\(control.name) control")

            // Each tap turns the entity the other way, and the control follows.
            for (state, value) in zip(control.states, control.values) {
                element.tap()
                XCTAssertTrue(
                    server.waitForState(of: control.entity, toBe: state, timeout: E2EFlow.Timeout.screen),
                    "\(control.name) is not \(state)"
                )
                waitForValue(value, of: element, "\(control.name) control")
            }
            system.removeControls()
        }
    }

    func test31ControlsThatRun() {
        system.removeControls()
        let scripts = scriptRuns()
        system.addControl("controlScript") {
            system.choose("E2E Script", for: "Script")
        }
        tap(system.control("controlScript"), until: { self.scriptRuns() > scripts }, "The script did not run")
        system.removeControls()

        let automations = runs(Entity.automationRuns)
        system.addControl("controlAutomation") {
            system.choose("E2E Automation", for: "Automation")
        }
        tap(
            system.control("controlAutomation"),
            until: { self.runs(Entity.automationRuns) > automations },
            "The automation did not run"
        )
        system.removeControls()

        turnOff(Entity.sceneTarget)
        system.addControl("controlScene") {
            system.choose("E2E Scene", for: "Scene")
        }
        tap(
            system.control("controlScene"),
            until: { self.server.state(of: Entity.sceneTarget) == "on" },
            "The scene was not activated"
        )
        system.removeControls()

        // A button's state is when it was last pressed.
        let pressed = server.state(of: Entity.button)
        XCTAssertNotNil(pressed, "Could not read the button's state")
        system.addControl("controlButton") {
            system.choose("E2E Button", for: "Button")
        }
        tap(
            system.control("controlButton"),
            until: { self.server.state(of: Entity.button).map { $0 != pressed } ?? false },
            "The button was not pressed"
        )
        system.removeControls()
    }

    func test32ControlsThatOpenTheApp() {
        system.removeControls()
        system.addControl("controlOpenHomeAssistant")
        system.control("controlOpenHomeAssistant").tap()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: E2EFlow.Timeout.screen), "The app did not open")
        system.removeControls()

        system.addControl("controlOpenPage") {
            system.choose("Map", for: "Page")
        }
        system.control("controlOpenPage").tap()
        wait(for: frontendPage("Map"), "Map page in the frontend")
        system.removeControls()

        system.addControl("controlOpenEntity") {
            system.choose("E2E Light", for: "Entity")
        }
        system.control("controlOpenEntity").tap()
        wait(for: moreInfoDialog("E2E Light"), "light's more info dialog")
        system.removeControls()

        system.addControl("controlOpenCamera") {
            system.choose("E2E Camera", for: "Camera")
        }
        system.control("controlOpenCamera").tap()
        // The camera's player names the entity it plays under the camera's name.
        wait(for: app.staticTexts["camera.e2e_camera"], "camera's player")
        system.removeControls()

        system.addControl("controlAssist")
        system.control("controlAssist").tap()
        waitForAssistListening()
        system.removeControls()
    }

    // MARK: - Elements

    private func wait(for element: XCUIElement, _ description: String) {
        flow.wait(for: element, timeout: E2EFlow.Timeout.frontend, description)
    }

    /// The icon of an entity tile, which is a toggle or a button depending on what the entity can do.
    private func icon(_ name: String, in widget: XCUIElement) -> XCUIElement {
        let types = [XCUIElement.ElementType.button, .switch].map(\.rawValue)
        return widget.descendants(matching: .any).matching(
            NSPredicate(format: "label == %@ AND elementType IN %@", name, types)
        ).firstMatch
    }

    /// The rest of an entity tile, which reads its name and state.
    private func tile(_ name: String, state: String, in widget: XCUIElement) -> XCUIElement {
        widget.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(name), \(state)")).firstMatch
    }

    /// The rest of a tile that shows no state, which reads its name as its icon does and comes after it.
    private func rest(of name: String, in widget: XCUIElement) -> XCUIElement {
        widget.buttons.matching(identifier: name).element(boundBy: 1)
    }

    /// Puts the frontend back on its first page, behind the Home Screen, so that the next tap is seen
    /// to open the page it is for.
    private func showFrontendAgain() {
        app.launch()
        flow.waitForFrontend("frontend")
        system.showHomeScreen()
    }

    /// Taps until the server shows what the tap is for. A widget that has just been drawn takes a
    /// moment before it takes taps, and nothing on it says when.
    private func tap(_ element: XCUIElement, until done: () -> Bool, _ failure: String) {
        for _ in 0 ..< 3 {
            element.tap()
            let deadline = Date().addingTimeInterval(E2EFlow.Timeout.optional * 2)
            while Date() < deadline {
                if done() { return }
                RunLoop.current.run(until: Date().addingTimeInterval(0.5))
            }
        }
        XCTFail(failure)
    }

    /// A widget takes no taps from the one that ran an intent until it is drawn again. Where the intent
    /// changes nothing the widget shows, there is only time to wait for.
    private func waitForRedraw() {
        RunLoop.current.run(until: Date().addingTimeInterval(5))
    }

    /// The frontend's page of an area: its name heads the page, where the dashboard lists it as a button.
    private func areaPage(_ name: String) -> XCUIElement {
        app.webViews.staticTexts[name]
    }

    private func waitForValue(_ value: String, of element: XCUIElement, _ description: String) {
        let expectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", value),
            object: element
        )
        XCTAssertEqual(
            XCTWaiter().wait(for: [expectation], timeout: E2EFlow.Timeout.screen),
            .completed,
            "The \(description) does not read \(value)"
        )
    }

    /// Waits for Assist to open in the app. Opened to listen, it asks for the microphone the first time.
    private func waitForAssistListening() {
        wait(for: app.navigationBars["Assist"], "Assist in the app")
        if let allow = flow.systemAlertButton(
            matching: NSPredicate(format: "label BEGINSWITH[c] 'Allow'"),
            timeout: E2EFlow.Timeout.optional
        ) {
            allow.tap()
        }
    }

    /// The frontend's more info dialog of an entity.
    private func moreInfoDialog(_ name: String) -> XCUIElement {
        app.webViews.descendants(matching: .any).matching(
            NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS[c] 'dialog'", name)
        ).firstMatch
    }

    /// A page of the frontend, which names the one it shows in the web view's title.
    private func frontendPage(_ title: String) -> XCUIElement {
        app.webViews.otherElements.matching(
            NSPredicate(format: "label BEGINSWITH %@ AND label ENDSWITH 'Home Assistant'", "\(title) ")
        ).firstMatch
    }

    // MARK: - Widget builder

    /// Opens the app's list of custom widgets, by the link the Custom widget itself opens it with.
    private func openWidgetBuilder() {
        app.open(URL(string: "\(Self.scheme)://createCustomWidget")!)
        wait(for: app.buttons["Create widget"], "list of custom widgets")
    }

    /// Deletes the custom widgets a run before this one built, so the Custom widget on the Home Screen
    /// starts empty.
    private func resetCustomWidgets() {
        openWidgetBuilder()
        let reset = app.buttons["Reset all custom widgets"]
        flow.scrollTo(reset, "reset button")
        reset.tap()
        flow.tap(flow.confirmationButton(labelContaining: "Yes"), timeout: E2EFlow.Timeout.screen, "reset confirmation")
        XCUIDevice.shared.press(.home)
    }

    /// Builds a custom widget from the list of them, adding its items in `items`.
    private func buildCustomWidget(named name: String, items: () -> Void) {
        flow.tap(app.buttons["Create widget"], timeout: E2EFlow.Timeout.frontend, "Create widget row")
        let field = app.textFields.matching(NSPredicate(format: "placeholderValue BEGINSWITH 'e.g. Living room'"))
            .firstMatch
        flow.wait(for: field, timeout: E2EFlow.Timeout.screen, "widget name field")
        flow.type(name, into: field, "widget name field")
        items()
        flow.tap(app.navigationBars.buttons["Save"], timeout: E2EFlow.Timeout.screen, "Save button")
        wait(for: app.staticTexts[name], "saved widget in the list")
    }

    /// Adds an entity to the widget being built. Added alone it goes through the screen its tile is
    /// set up on, where `setUp` runs.
    private func addItem(_ name: String, _ entityID: String, setUp: () -> Void = {}) {
        let add = app.buttons["Add item"].firstMatch
        flow.scrollTo(add, "Add item button")
        add.tap()
        let search = app.textFields.matching(NSPredicate(format: "placeholderValue BEGINSWITH 'Entity name'"))
            .firstMatch
        flow.wait(for: search, timeout: E2EFlow.Timeout.screen, "entity search field")
        flow.type(entityID, into: search, "entity search field")
        // Searched by its ID, the entity is the only one listed, under its name.
        flow.tap(row(name), timeout: E2EFlow.Timeout.screen, "\(name) in the list")
        flow.tap(app.buttons["Add 1"], timeout: E2EFlow.Timeout.screen, "Add button of the list")
        wait(for: app.staticTexts["Icon tap behavior"], "tile's settings")
        setUp()
        flow.tap(
            app.navigationBars.buttons["Add"],
            timeout: E2EFlow.Timeout.screen,
            "Add button of the tile's settings"
        )
        XCTAssertTrue(
            app.staticTexts["Icon tap behavior"].waitForNonExistence(timeout: E2EFlow.Timeout.screen),
            "The tile's settings stayed open"
        )
    }

    /// Turns on a switch that spans its row, where only the knob at the trailing edge takes the tap.
    private func turnOn(_ toggle: XCUIElement, _ description: String) {
        flow.wait(for: toggle, timeout: E2EFlow.Timeout.screen, description)
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        XCTAssertEqual(toggle.value as? String, "1", "The \(description) is not on")
    }

    private func chooseBehavior(_ behavior: String, for title: String) {
        flow.tap(control(of: title, .button), timeout: E2EFlow.Timeout.screen, title)
        flow.tap(app.buttons[behavior].firstMatch, timeout: E2EFlow.Timeout.screen, "\(behavior) in the menu")
    }

    /// Picks what a behavior needs out of the sheet its row opens, searching for it where the list is long.
    private func pick(_ option: String, for title: String, searching term: String?) {
        flow.tap(control(of: title, .button), timeout: E2EFlow.Timeout.screen, title)
        if let term {
            let search = app.searchFields["Search"].firstMatch
            flow.wait(for: search, timeout: E2EFlow.Timeout.screen, "search field of \(title)")
            flow.type(term, into: search, "search field of \(title)")
        }
        flow.tap(row(option), timeout: E2EFlow.Timeout.screen, "\(option) in the list of \(title)")
    }

    private func enter(_ text: String, in placeholder: String) {
        let field = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", placeholder)).firstMatch
        flow.wait(for: field, timeout: E2EFlow.Timeout.screen, "\(placeholder) field")
        flow.type(text, into: field, "\(placeholder) field")
    }

    /// A row of one of the app's lists, which reads the name of what it lists and, for some, more after
    /// a comma. The frontend behind the list names its tiles after the same entities, with their state
    /// on a line of its own.
    private func row(_ name: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", name, "\(name), ")).firstMatch
    }

    /// The control of a row of the tile's settings, which sits on the row after its title.
    private func control(of title: String, _ type: XCUIElement.ElementType) -> XCUIElement {
        flow.wait(for: app.staticTexts[title].firstMatch, timeout: E2EFlow.Timeout.screen, "\(title) row")
        // The last one with that title: a section can be headed by the title of one of its rows.
        let labels = app.staticTexts.matching(identifier: title)
        let frame = labels.element(boundBy: labels.count - 1).frame
        let controls = app.descendants(matching: type).matching(
            NSPredicate { object, _ in
                guard let control = object as? XCUIElementAttributes else { return false }
                return abs(control.frame.midY - frame.midY) < 8 && control.frame.minX >= frame.maxX
            }
        )
        // The last one: the screen these settings slid over is still listed, ahead of them.
        return controls.element(boundBy: max(controls.count - 1, 0))
    }

    // MARK: - Server

    private func prepareServer() {
        if server.state(of: Entity.calendar) == nil {
            let flow = server.post("api/config/config_entries/flow", json: ["handler": "local_calendar"])
            let flowID = (flow as? [String: Any])?["flow_id"] as? String ?? ""
            server.post("api/config/config_entries/flow/\(flowID)", json: ["calendar_name": "E2E Calendar"])
        }

        server.command("energy/save_prefs", [
            "energy_sources": [["type": "grid", "stat_energy_from": Self.gridStatistic]],
            "device_consumption": [],
        ])

        // What Common Controls shows is what this user called most at this time of day. The day is
        // split in four, so a call made just before the next part begins would count for nothing by
        // the time the widget asks.
        waitOutTimeOfDayChange()
        for _ in 0 ..< 3 {
            server.callService("light", "turn_on", ["entity_id": Entity.light])
            server.callService("light", "turn_off", ["entity_id": Entity.light])
        }
        server.callService("switch", "turn_off", ["entity_id": Entity.switch])
        // The calls are read back from the recorder, which writes every few seconds.
        RunLoop.current.run(until: Date().addingTimeInterval(10))
    }

    private func waitOutTimeOfDayChange() {
        let config = server.get("api/config") as? [String: Any]
        guard let timeZone = (config?["time_zone"] as? String).flatMap(TimeZone.init(identifier:)) else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let now = calendar.dateComponents([.hour, .minute], from: Date())
        let minutesLeft = 60 - (now.minute ?? 0)
        // The parts begin at 6, 12, 18 and 22, by the server's clock.
        if [5, 11, 17, 21].contains(now.hour ?? 0), minutesLeft <= 15 {
            RunLoop.current.run(until: Date().addingTimeInterval(TimeInterval(minutesLeft * 60 + 30)))
        }
    }

    private func turnOff(_ entityID: String) {
        let domain = String(entityID.prefix { $0 != "." })
        server.callService(domain, "turn_off", ["entity_id": entityID])
    }

    private func scriptRuns() -> Int {
        runs(Entity.scriptRuns)
    }

    /// How many times a script or an automation of the fixture ran, which a counter holds for each.
    /// Fails rather than answer zero when the server cannot be read: a count that only looks like it
    /// went up would pass for the tap having worked.
    private func runs(_ counter: String) -> Int {
        guard let runs = server.state(of: counter).flatMap(Int.init) else {
            XCTFail("Could not read \(counter)")
            return .max
        }
        return runs
    }

    /// Imports the home's grid consumption for the hour that is running, counted from zero, so it is
    /// today's, this week's and this month's whatever the time zone of the server or the simulator.
    private func importGridConsumption(_ kilowattHours: Double) {
        let hour = Date(timeIntervalSince1970: (Date().timeIntervalSince1970 / 3600).rounded(.down) * 3600)
        let formatter = ISO8601DateFormatter()
        // Whatever an earlier import left would count as consumed before today.
        server.command("recorder/clear_statistics", ["statistic_ids": [Self.gridStatistic]])
        server.command("recorder/import_statistics", [
            "metadata": [
                "mean_type": 0,
                "has_sum": true,
                "name": "E2E Grid",
                "source": "e2e",
                "statistic_id": Self.gridStatistic,
                "unit_class": "energy",
                "unit_of_measurement": "kWh",
            ],
            "stats": [
                ["start": formatter.string(from: hour.addingTimeInterval(-48 * 3600)), "state": 0, "sum": 0],
                ["start": formatter.string(from: hour), "state": kilowattHours, "sum": kilowattHours],
            ],
        ])
        // Imports are queued behind whatever the recorder is writing, so a widget asked to load before
        // this one is read back would show what was there before it.
        let deadline = Date().addingTimeInterval(E2EFlow.Timeout.screen)
        repeat {
            let statistics = server.command("recorder/statistics_during_period", [
                "start_time": formatter.string(from: hour),
                "statistic_ids": [Self.gridStatistic],
                "period": "hour",
                "types": ["sum"],
            ]) as? [String: Any]
            let imported = (statistics?[Self.gridStatistic] as? [[String: Any]])?.last?["sum"] as? Double
            if imported == kilowattHours {
                return
            }
            RunLoop.current.run(until: Date().addingTimeInterval(1))
        } while Date() < deadline
        XCTFail("Home Assistant never listed the imported grid consumption")
    }

    private func todoItems() -> [String] {
        let response = server.callService(
            "todo",
            "get_items",
            ["entity_id": Entity.todoList, "status": "needs_action"],
            response: true
        ) as? [String: Any]
        let lists = response?["service_response"] as? [String: Any]
        let items = (lists?[Entity.todoList] as? [String: Any])?["items"] as? [[String: Any]] ?? []
        return items.compactMap { $0["summary"] as? String }
    }

    private func setTodoItems(_ items: [String]) {
        let current = todoItems()
        if !current.isEmpty {
            server.callService("todo", "remove_item", ["entity_id": Entity.todoList, "item": current])
        }
        server.callService("todo", "remove_completed_items", ["entity_id": Entity.todoList])
        for item in items {
            server.callService("todo", "add_item", ["entity_id": Entity.todoList, "item": item])
        }
    }

    private func clearCalendar() {
        let formatter = ISO8601DateFormatter()
        let start = formatter.string(from: Date().addingTimeInterval(-24 * 3600))
        let end = formatter.string(from: Date().addingTimeInterval(30 * 24 * 3600))
        let events = server.get("api/calendars/\(Entity.calendar)?start=\(start)&end=\(end)") as? [[String: Any]] ?? []
        for uid in events.compactMap({ $0["uid"] as? String }) {
            server.command("calendar/event/delete", ["entity_id": Entity.calendar, "uid": uid])
        }
    }

    private func addEvent(_ summary: String, inHours hours: Double) {
        let formatter = ISO8601DateFormatter()
        let start = Date().addingTimeInterval(hours * 3600)
        server.callService("calendar", "create_event", [
            "entity_id": Entity.calendar,
            "summary": summary,
            "start_date_time": formatter.string(from: start),
            "end_date_time": formatter.string(from: start.addingTimeInterval(1800)),
        ])
    }
}
