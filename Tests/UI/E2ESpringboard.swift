import XCTest

/// Drives what iOS shows of the app outside it, the way a person does: the widget galleries of the
/// Home Screen, the Lock Screen and Control Center, and the editor a widget or a control is set up in.
///
/// The system's own screens carry no identifiers the app owns, so they are found by the ones iOS 27
/// gives them.
final class E2ESpringboard {
    /// The app's name on the Home Screen. The flows run a Debug build, which is named apart from the
    /// App Store one.
    static let appName = buildSetting("E2EAppDisplayName")
    /// The bundle identifier of that build's widget extension.
    static let widgetExtension = "\(buildSetting("E2EAppBundleIdentifier")).Widgets"

    private static func buildSetting(_ key: String) -> String {
        Bundle(for: E2ESpringboard.self).object(forInfoDictionaryKey: key) as? String ?? ""
    }

    /// The sizes that fit the Home Screen page the app's icon is on without moving the icon off it.
    enum Size: String {
        case small = "Small"
        case medium = "Medium"
    }

    private enum Timeout {
        static let element: TimeInterval = 60
        static let menu: TimeInterval = 10
    }

    let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    // MARK: - Home Screen

    /// The app's widget on the Home Screen. The flows keep one there at a time.
    var widget: XCUIElement {
        // Within the Home Screen: the Lock Screen lists its round widgets the same way.
        springboard.otherElements["Home screen icons"].icons.matching(
            NSPredicate(format: "identifier == %@ AND value BEGINSWITH 'Widget'", Self.appName)
        ).firstMatch
    }

    private var appIcon: XCUIElement {
        springboard.icons.matching(
            NSPredicate(format: "identifier == %@ AND NOT (value BEGINSWITH 'Widget')", Self.appName)
        ).firstMatch
    }

    /// Shows the Home Screen page holding the app's icon, which is where its widgets are added.
    func showHomeScreen() {
        XCUIDevice.shared.press(.home)
        _ = appIcon.waitForExistence(timeout: Timeout.menu)
        for _ in 0 ..< 8 where !E2EFlow.canTap(appIcon) {
            // What a test that failed left up stays over the Home Screen: a permission request it never
            // answered, or the Lock Screen while it was being customized, with or without its gallery.
            let request = springboard.alerts.buttons.firstMatch
            let cancel = springboard.buttons[LockScreen.cancel]
            if request.exists {
                request.tap()
            } else if cancel.exists {
                cancel.tap()
                XCUIDevice.shared.press(.home)
            } else if springboard.buttons[LockScreen.grabber].exists {
                springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15)).tap()
            } else if appIcon.exists {
                springboard.swipeLeft()
            } else {
                XCUIDevice.shared.press(.home)
            }
        }
        XCTAssertTrue(E2EFlow.canTap(appIcon), "Could not find the Home Screen page with the app's icon")
    }

    /// Adds one of the app's widgets from the gallery, where every widget is a page per size.
    @discardableResult
    func addWidget(_ name: String, size: Size) -> XCUIElement {
        editHomeScreen()
        tap(springboard.buttons["Edit"], "Home Screen's Edit button")
        tap(springboard.buttons["Add Widget"], "Add Widget menu item")

        type("Home Assistant", into: springboard.searchFields["Search Widgets"], "widget gallery's search field")
        tap(springboard.cells[Self.appName].firstMatch, "app in the widget gallery")

        let pages = springboard.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(Self.appName), "))
        let wanted = pages.matching(
            NSPredicate(format: "label == %@ AND value == %@", "\(Self.appName), \(name)", "Widget, \(size.rawValue)")
        ).firstMatch
        wait(for: pages.firstMatch, "app's widgets in the gallery")
        for _ in 0 ..< 80 where !isCentered(wanted) {
            pages.firstMatch.swipeLeft()
        }
        XCTAssertTrue(isCentered(wanted), "The gallery has no \(size.rawValue) \(name) widget")

        let add = springboard.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget'")).firstMatch
        tap(add, "gallery's Add Widget button")
        tap(springboard.buttons["Done"], "Home Screen's Done button")
        wait(for: widget, "\(name) widget on the Home Screen")
        return widget
    }

    /// Removes the app's widgets from the Home Screen page with its icon.
    func removeWidgets() {
        showHomeScreen()
        guard widget.exists else { return }
        editHomeScreen()
        for _ in 0 ..< 5 where widget.exists {
            tap(widget.buttons["DeleteButton"], "widget's remove button")
            tap(springboard.alerts.buttons["Remove"], "Remove confirmation")
            _ = springboard.alerts.firstMatch.waitForNonExistence(timeout: Timeout.menu)
        }
        XCTAssertFalse(widget.exists, "The app's widget stayed on the Home Screen")
        tap(springboard.buttons["Done"], "Home Screen's Done button")
    }

    /// Opens the editor of the widget on the Home Screen.
    func editWidget() {
        editHomeScreen()
        tap(widget, "widget")
        waitForEditor()
    }

    /// Closes the editor of the widget on the Home Screen, which is what saves its configuration.
    func closeWidgetEditor() {
        closeEditor()
        tap(springboard.buttons["Done"], "Home Screen's Done button")
    }

    /// Makes the Home Screen editable. Reached through the app's icon rather than a widget: a widget
    /// that has run an action keeps pulsing while its own menu is up, and every tap made meanwhile
    /// first waits a minute for the screen to settle.
    private func editHomeScreen() {
        showHomeScreen()
        appIcon.press(forDuration: 1.2)
        let editHomeScreen = "com.apple.springboardhome.application-shortcut-item.rearrange-icons"
        tap(springboard.buttons[editHomeScreen], "Edit Home Screen menu item")
        wait(for: springboard.buttons["Done"], "Home Screen's Done button")
    }

    // MARK: - Lock Screen

    enum Shape: String {
        case circular = "Circular"
        case rectangular = "Rectangular"
    }

    private enum LockScreen {
        static let customize = "posterboard-customize-button"
        static let done = "editing-done"
        static let cancel = "editing-cancel"
        static let row = "grouped-widgets-reticle-view"
        static let inline = "inline-widget-reticle-view"
        static let grabber = "Sheet Grabber"
        /// How far above the gallery's grabber the row of widgets is moved to while the gallery is up.
        static let rowAboveGrabber: CGFloat = 128
    }

    /// One of the app's widgets in the row under the Lock Screen's clock, which carries its extension
    /// and kind as its identifier.
    func lockScreenWidget(_ kind: String) -> XCUIElement {
        springboard.buttons["\(Self.widgetExtension):\(kind)"].firstMatch
    }

    /// The app's widget in the line above the Lock Screen's clock, identified the same way.
    func inlineLockScreenWidget(_ kind: String) -> XCUIElement {
        springboard.otherElements["\(Self.widgetExtension):\(kind)"].firstMatch
    }

    /// Shows the Lock Screen over whatever is on screen, the way Notification Center is pulled down.
    func showLockScreen() {
        XCUIDevice.shared.press(.home)
        let lockScreen = springboard.otherElements["lockscreen-date-view"]
        let top = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.005))
        let middle = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.7))
        // A pull that starts while the Home Screen is still settling is taken for something else.
        for _ in 0 ..< 3 where !lockScreen.waitForExistence(timeout: Timeout.menu / 2) {
            top.press(forDuration: 0.1, thenDragTo: middle)
        }
        wait(for: lockScreen, "Lock Screen")
    }

    /// Starts customizing the Lock Screen.
    func editLockScreen() {
        showLockScreen()
        springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(forDuration: 2)
        tap(springboard.buttons[LockScreen.customize], "Lock Screen's Customize button")
        wait(for: springboard.buttons[LockScreen.done], "Lock Screen editor")
    }

    /// Saves the Lock Screen and leaves it showing.
    func finishEditingLockScreen() {
        tap(springboard.buttons[LockScreen.done], "Lock Screen editor's Done button")
        let wallpaper = springboard.cells
            .matching(NSPredicate(format: "identifier BEGINSWITH 'posterboard-posteruuid'"))
        tap(wallpaper.firstMatch, "wallpaper")
        wait(for: springboard.otherElements["lockscreen-date-view"], "Lock Screen")
    }

    /// Adds one of the app's widgets to the row under the clock, while the Lock Screen is edited.
    func addLockScreenWidget(_ name: String, shape: Shape) {
        tap(springboard.buttons[LockScreen.row].firstMatch, "Lock Screen's row of widgets")
        tap(springboard.cells[Self.appName].firstMatch, "app in the Lock Screen gallery")
        let wanted = springboard.buttons.matching(
            NSPredicate(format: "label == %@ AND value == %@", "\(Self.appName), \(name)", "Widget, \(shape.rawValue)")
        ).firstMatch
        wait(for: wanted, "\(shape.rawValue) \(name) widget in the Lock Screen gallery")
        let gallery = springboard.scrollViews["complicationGalleryScrollView"]
        for _ in 0 ..< 8 where !wanted.isHittable {
            gallery.swipeLeft()
        }
        wanted.tap()
        tap(springboard.buttons["close"], "gallery's close button")
        closeLockScreenGallery()
    }

    /// Opens the editor of one of the app's widgets in the row, while the Lock Screen is edited.
    func editLockScreenWidget(_ kind: String) {
        tapInRow(lockScreenWidget(kind), at: CGVector(dx: 0.5, dy: 0.5))
        waitForEditor()
    }

    /// Removes the app's widgets from the row, while the Lock Screen is edited.
    func removeLockScreenWidgets() {
        let widgets = springboard.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "\(Self.widgetExtension):")
        )
        for _ in 0 ..< 6 where widgets.firstMatch.exists {
            // Its remove button sits on its leading top corner.
            tapInRow(widgets.firstMatch, at: CGVector(dx: 0.02, dy: 0.02))
            closeLockScreenGallery()
        }
        XCTAssertFalse(widgets.firstMatch.exists, "The app's widgets stayed on the Lock Screen")
    }

    /// Puts one of the app's widgets, or the system's date with `nil`, in the line above the clock,
    /// while the Lock Screen is edited.
    func setInlineLockScreenWidget(_ name: String?) {
        tap(springboard.buttons[LockScreen.inline], "Lock Screen's line above the clock")
        let option = name.map { springboard.cells["\(Self.appName), \($0), Top Widget"] } ?? springboard.cells["Date"]
        wait(for: springboard.buttons[LockScreen.grabber], "Lock Screen gallery")
        // The gallery lists every app's widgets, and only holds the rows near the ones on screen.
        let lower = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        let upper = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        for _ in 0 ..< 10 where !E2EFlow.canTap(option) {
            if name == nil {
                upper.press(forDuration: 0.1, thenDragTo: lower)
            } else {
                lower.press(forDuration: 0.1, thenDragTo: upper)
            }
        }
        tap(option, "\(name ?? "Date") in the gallery of the line above the clock")
        closeLockScreenGallery()
    }

    /// Opens the editor of the app's widget in the line above the clock, while the Lock Screen is edited.
    func editInlineLockScreenWidget() {
        let inline = springboard.buttons[LockScreen.inline]
        wait(for: inline, "Lock Screen's line above the clock")
        let frame = inline.frame
        inline.tap()
        wait(for: springboard.buttons[LockScreen.grabber], "Lock Screen gallery")
        // The line stays where it is with the gallery up, out of what accessibility sees, and a tap
        // on it there edits its widget.
        springboard.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: frame.midX, dy: frame.midY)).tap()
        waitForEditor()
    }

    /// Closes the editor of a widget on the Lock Screen, which has a button for it.
    func closeLockScreenWidgetEditor() {
        tap(springboard.buttons["Close"], "widget editor's Close button")
        closeLockScreenGallery()
    }

    /// The gallery only covers the lower half, and a tap above it puts it away.
    private func closeLockScreenGallery() {
        let grabber = springboard.buttons[LockScreen.grabber]
        wait(for: grabber, "Lock Screen gallery")
        springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15)).tap()
        XCTAssertTrue(grabber.waitForNonExistence(timeout: Timeout.menu), "The Lock Screen gallery stayed open")
    }

    /// Taps a widget of the row at a point of its frame, with the gallery up. A first tap on a widget
    /// brings the gallery up, which moves the row up to make room and takes its widgets out of what
    /// accessibility sees: from there they are reached by where they were, moved up with the row.
    private func tapInRow(_ widget: XCUIElement, at offset: CGVector) {
        wait(for: widget, "widget on the Lock Screen")
        // The row centers its widgets again whenever one is added or removed, and takes a moment to.
        var frame = widget.frame
        for _ in 0 ..< 10 {
            RunLoop.current.run(until: Date().addingTimeInterval(0.5))
            let settled = widget.frame
            if settled == frame { break }
            frame = settled
        }
        let row = springboard.buttons[LockScreen.row].firstMatch.frame
        widget.tap()
        let grabber = springboard.buttons[LockScreen.grabber]
        wait(for: grabber, "Lock Screen gallery")
        let moved = grabber.frame.minY - LockScreen.rowAboveGrabber - row.minY
        springboard.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(
            dx: frame.minX + frame.width * offset.dx,
            dy: frame.minY + frame.height * offset.dy + moved
        )).tap()
    }

    // MARK: - Control Center

    /// One of the app's controls in Control Center, which carries its kind as its identifier.
    func control(_ kind: String) -> XCUIElement {
        springboard.buttons[kind].firstMatch
    }

    func openControlCenter() {
        XCUIDevice.shared.press(.home)
        let controlCenter = springboard.buttons["Add Controls"]
        let corner = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.005))
        let middle = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.6))
        // A pull that starts while the Home Screen is still settling is taken for something else.
        for _ in 0 ..< 3 where !controlCenter.waitForExistence(timeout: Timeout.menu / 2) {
            corner.press(forDuration: 0.1, thenDragTo: middle)
        }
        wait(for: controlCenter, "Control Center")
    }

    /// Adds one of the app's controls to Control Center, which is left open.
    func addControl(_ kind: String) {
        addControlToGrid(kind)
        leaveControlCenterEditing()
        wait(for: control(kind), "\(kind) control")
    }

    /// Adds one of the app's controls to Control Center, which is left open, and sets it up in its editor.
    func addControl(_ kind: String, setUp: () -> Void) {
        addControlToGrid(kind)
        // While Control Center is being edited, a control is no more than its remove button as far as
        // accessibility goes. The control itself extends down and right of it, and opens its editor
        // when tapped; one that cannot do without being set up opens it on its own.
        if !editorTitle.waitForExistence(timeout: Timeout.menu / 2) {
            let remove = springboard.buttons["DeleteButton"].firstMatch
            wait(for: remove, "added control")
            remove.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 48, dy: 48)).tap()
        }
        waitForEditor()
        setUp()
        closeEditor()
        leaveControlCenterEditing()
        wait(for: control(kind), "\(kind) control")
    }

    private func addControlToGrid(_ kind: String) {
        openControlCenter()
        tap(springboard.buttons["Add Controls"], "Control Center's add button")
        tap(springboard.buttons["Add a Control"], "Add a Control button")
        type("Home Assistant", into: springboard.searchFields["Search Controls"], "controls gallery's search field")
        tap(springboard.buttons[kind], "\(kind) in the controls gallery")
        XCTAssertTrue(
            springboard.searchFields["Search Controls"].waitForNonExistence(timeout: Timeout.menu),
            "The controls gallery stayed open"
        )
    }

    /// Removes the controls from Control Center, where the flows keep one of the app's at a time.
    func removeControls() {
        openControlCenter()
        tap(springboard.buttons["Add Controls"], "Control Center's add button")
        let remove = springboard.buttons["DeleteButton"].firstMatch
        var removed = 0
        while removed < 8, remove.waitForExistence(timeout: Timeout.menu / 2) {
            remove.tap()
            removed += 1
        }
        leaveControlCenterEditing()
        XCUIDevice.shared.press(.home)
    }

    /// A tap on what is left empty of the grid ends the editing.
    private func leaveControlCenterEditing() {
        springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8)).tap()
        wait(for: springboard.buttons["Add Controls"], "Control Center after editing")
    }

    // MARK: - Editor

    /// Picks the value of a parameter with one value: an entity out of a searchable list, or an option
    /// out of a menu.
    func choose(_ option: String, for parameter: String) {
        // Titles line up along the leading edge, which tells a title from a value reading the same,
        // as an entity gauge's "Entity" source does.
        let title = springboard.staticTexts.matching(identifier: parameter).matching(
            NSPredicate { object, _ in
                (object as? XCUIElementAttributes).map { $0.frame.minX < 100 } ?? false
            }
        ).firstMatch
        reveal(title, "\(parameter) parameter")
        // The control showing the value sits on the parameter's row, after its title. It reads the value,
        // which tells it from the unlabelled buttons of the Home Screen behind the editor.
        let frame = title.frame
        let value = springboard.buttons.matching(
            NSPredicate { object, _ in
                guard let button = object as? XCUIElementAttributes, !button.label.isEmpty else { return false }
                return abs(button.frame.midY - frame.midY) < 12 && button.frame.minX >= frame.maxX
            }
        ).firstMatch
        tap(value, "\(parameter) parameter's value")
        select(option, "\(parameter) option")
    }

    /// Adds a value to a parameter that takes several: either a list that grows, or a fixed number
    /// of places to fill.
    func add(_ option: String, to parameter: String) {
        let header = springboard.otherElements[parameter].firstMatch
        reveal(header, "\(parameter) parameter")
        let top = header.frame.maxY
        let place = springboard.buttons.matching(
            NSPredicate(format: "identifier == 'editor.list.add-item' OR label == 'Choose'")
        ).matching(
            NSPredicate { object, _ in
                (object as? XCUIElementAttributes).map { $0.frame.minY >= top - 1 } ?? false
            }
        ).firstMatch
        tap(place, "\(parameter) parameter's next place")
        select(option, "\(parameter) option")
    }

    func setSwitch(_ parameter: String, on: Bool) {
        let toggle = springboard.switches[parameter].firstMatch
        reveal(toggle, "\(parameter) switch")
        if (toggle.value as? String == "1") != on {
            // The row is the switch as far as accessibility goes; its knob sits at the trailing edge.
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        }
        XCTAssertEqual(toggle.value as? String, on ? "1" : "0", "The \(parameter) switch did not change")
    }

    func enter(_ text: String, in parameter: String) {
        let field = springboard.textFields.matching(NSPredicate(format: "placeholderValue == %@", parameter)).firstMatch
        reveal(field, "\(parameter) field")
        type(text, into: field, "\(parameter) field")
    }

    /// Closes the editor by tapping beside it.
    func closeEditor() {
        springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.5)).tap()
        XCTAssertTrue(editorTitle.waitForNonExistence(timeout: Timeout.menu), "The widget editor stayed open")
    }

    /// The editor is headed by the widget's name followed by the app's.
    private var editorTitle: XCUIElement {
        springboard.otherElements.matching(NSPredicate(format: "label ENDSWITH %@", ", \(Self.appName)")).firstMatch
    }

    private func waitForEditor() {
        wait(for: editorTitle, "widget editor")
        // The editor asks the app's extension for the options before it shows any parameter.
        XCTAssertTrue(
            springboard.activityIndicators.firstMatch.waitForNonExistence(timeout: Timeout.element),
            "The widget editor never finished loading"
        )
    }

    /// Scrolls the editor until a parameter further down it exists.
    private func reveal(_ element: XCUIElement, _ description: String) {
        if !element.waitForExistence(timeout: Timeout.menu) {
            let lower = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.65))
            let upper = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35))
            for _ in 0 ..< 6 where !element.exists {
                lower.press(forDuration: 0.1, thenDragTo: upper)
            }
        }
        XCTAssertTrue(element.exists, "The editor has no \(description)")
    }

    private func select(_ option: String, _ description: String) {
        let search = springboard.searchFields["Search"]
        // A menu names an entity with its ID after its name.
        let entity = "\(NSRegularExpression.escapedPattern(for: option)), [a-z_]+\\.[a-z0-9_]+"
        let menuItem = springboard.buttons.matching(
            NSPredicate(format: "label == %@ OR label MATCHES %@", option, entity)
        ).firstMatch
        let deadline = Date().addingTimeInterval(Timeout.element)
        while !search.exists, !menuItem.exists, Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        }

        guard search.exists else {
            tap(menuItem, description)
            return
        }

        type(option, into: search, "search field for the \(description)")
        // The last one named that: a widget behind the list may show the same entity, ahead of it.
        let found = springboard.staticTexts.matching(identifier: option)
        wait(for: found.firstMatch, description)
        found.element(boundBy: found.count - 1).tap()
        XCTAssertTrue(search.waitForNonExistence(timeout: Timeout.menu), "The list of the \(description) stayed open")
    }

    // MARK: - Helpers

    func wait(for element: XCUIElement, _ description: String) {
        XCTAssertTrue(element.waitForExistence(timeout: Timeout.element), "Timed out waiting for the \(description)")
    }

    func tap(_ element: XCUIElement, _ description: String) {
        wait(for: element, description)
        element.tap()
    }

    private func type(_ text: String, into field: XCUIElement, _ description: String) {
        tap(field, description)
        // The keyboard is still sliding in when the field takes focus; keys pressed before it settles are dropped.
        RunLoop.current.run(until: Date().addingTimeInterval(1))
        field.typeText(text)
    }

    /// Whether a gallery page is the one in front, rather than still sliding in or out.
    private func isCentered(_ page: XCUIElement) -> Bool {
        guard page.exists else { return false }
        return abs(page.frame.midX - springboard.frame.midX) < 20
    }
}
