#if os(tvOS)
import SwiftUI

/// The words only the television's dashboards say. Whoever shows them hands these over in the
/// user's language; the defaults are English, for previews and tests.
public struct TVDashboardStrings {
    public var unsupportedCard: (_ type: String) -> String = { "The “\($0)” card is not available on Apple TV yet" }
    public var onlyCustomCards = "This page only has custom cards, which cannot be shown on Apple TV"
    /// Where a web page would be.
    public var webPage = "tvOS does not support web browsers, so this page cannot be shown"
    /// The same, beside a code that opens the page on a phone.
    public var webPageWithCode = "tvOS does not support web browsers. Scan the code to open this page on your phone."
    public var zoomIn = "Zoom in"
    public var zoomOut = "Zoom out"
    public var moveMap = "Move the map"
    /// What the remote does while it moves the map.
    public var moveMapHint = "Press the arrows to move the map, and Select when done"
    public var turnOn = "Turn on"
    public var turnOff = "Turn off"
    public var open = "Open"
    public var close = "Close"
    public var stop = "Stop"
    public var lock = "Lock"
    public var unlock = "Unlock"
    public var brightness = "Brightness"
    public var position = "Position"
    public var speed = "Speed"
    public var temperature = "Temperature"
    public var volume = "Volume"
    public var value = "Value"
    public var increase = "Increase"
    public var decrease = "Decrease"
    public var mute = "Mute"
    public var unmute = "Unmute"
    public var energy = TVEnergyStrings()
    /// What one of the frontend's named colours is called.
    public var colorName: (_ color: DashboardColorName) -> String = {
        DashboardFrontendWords.english.text("ui.components.color-picker.colors.\($0.rawValue)")
    }

    public var mediaControl: (_ control: MediaPlayerControl) -> String = { control in
        switch control {
        case .turnOn: "Turn on"
        case .turnOff: "Turn off"
        case .shuffle: "Shuffle"
        case .previousTrack: "Previous"
        case .play: "Play"
        case .pause: "Pause"
        case .stop: "Stop"
        case .nextTrack: "Next"
        case .repeat: "Repeat"
        }
    }

    public init() {}
}

public extension EnvironmentValues {
    @Entry var tvDashboardStrings = TVDashboardStrings()
}
#endif
