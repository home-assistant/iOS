import ObjectMapper
@testable import Shared
import Testing
import UserNotifications

struct NotificationActionTests {
    @Test func anSFSymbolsIconBecomesTheActionsIcon() {
        let action = NotificationAction(identifier: "OPEN", title: "Open", icon: "sfsymbols:door.left.hand.open")
        #expect(action.action.icon != nil)
    }

    @Test func anyOtherIconIsLeftOff() {
        let action = NotificationAction(identifier: "OPEN", title: "Open", icon: "mdi:door")
        #expect(action.action.icon == nil)
    }

    @Test func optionsFollowTheActionsFlags() {
        var action = NotificationAction()
        #expect(action.options == [])

        action.authenticationRequired = true
        #expect(action.options == [.authenticationRequired])

        action.destructive = true
        #expect(action.options == [.authenticationRequired, .destructive])

        action.foreground = true
        #expect(action.options == [.authenticationRequired, .destructive, .foreground])
    }

    @Test func buildsAPlainNotificationAction() {
        let action = NotificationAction(identifier: "OPEN", title: "Open", foreground: true).action

        #expect(!(action is UNTextInputNotificationAction))
        #expect(action.identifier == "OPEN")
        #expect(action.title == "Open")
        #expect(action.options == [.foreground])
    }

    @Test func buildsATextInputNotificationAction() throws {
        let action = NotificationAction(
            identifier: "REPLY",
            title: "Reply",
            textInput: true,
            textInputButtonTitle: "Send",
            textInputPlaceholder: "Message"
        ).action

        let textInput = try #require(action as? UNTextInputNotificationAction)
        #expect(textInput.identifier == "REPLY")
        #expect(textInput.textInputButtonTitle == "Send")
        #expect(textInput.textInputPlaceholder == "Message")
    }

    @Test func readsEveryFieldOfAPayloadAction() throws {
        let source = try NotificationPayloadAction(JSON: [
            "title": "Do It",
            "identifier": "do_it",
            "authenticationRequired": true,
            "activationMode": "Foreground",
            "destructive": true,
            "behavior": "TextInput",
            "textInputButtonTitle": "Go",
            "textInputPlaceholder": "Value",
            "icon": "sfsymbols:house",
        ])

        let action = NotificationAction(action: source)
        #expect(action.identifier == "do_it")
        #expect(action.title == "Do It")
        #expect(action.authenticationRequired)
        #expect(action.foreground)
        #expect(action.destructive)
        #expect(action.textInput)
        #expect(action.textInputButtonTitle == "Go")
        #expect(action.textInputPlaceholder == "Value")
        #expect(action.icon == "sfsymbols:house")
    }

    @Test func aPayloadActionFallsBackToDefaults() throws {
        let action = try NotificationAction(action: NotificationPayloadAction(JSON: [
            "title": "Simple",
            "identifier": "simple",
        ]))

        #expect(!action.foreground)
        #expect(!action.destructive)
        #expect(!action.textInput)
        #expect(!action.authenticationRequired)
        // falls back to the localized defaults rather than empty strings
        #expect(!action.textInputButtonTitle.isEmpty)
        #expect(!action.textInputPlaceholder.isEmpty)
    }

    @Test func aPayloadActionWithAURLOpensTheApp() throws {
        let source = try NotificationPayloadAction(JSON: [
            "action": "OPEN",
            "title": "Open",
            "uri": "/lovelace/cameras",
        ])

        #expect(source.identifier == "OPEN")
        #expect(source.url == "/lovelace/cameras")
        #expect(NotificationAction(action: source).foreground)
    }

    @Test func aPayloadActionCalledReplyTakesText() throws {
        let source = try NotificationPayloadAction(JSON: ["action": "reply", "title": "Reply"])

        #expect(NotificationAction(action: source).textInput)
    }
}
