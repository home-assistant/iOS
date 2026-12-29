import Shared

extension TVDashboardStrings {
    /// The words of the TV's dashboards, in the app's language.
    static var app: TVDashboardStrings {
        typealias Strings = L10n.TvApp.Control
        var strings = TVDashboardStrings()
        strings.energy = .app
        strings.unsupportedCard = { L10n.TvApp.Unavailable.card($0) }
        strings.onlyCustomCards = L10n.TvApp.Unavailable.onlyCustomCards
        strings.webPage = L10n.TvApp.WebPage.unavailable
        strings.webPageWithCode = L10n.TvApp.WebPage.scan
        strings.zoomIn = L10n.TvApp.Map.zoomIn
        strings.zoomOut = L10n.TvApp.Map.zoomOut
        strings.moveMap = L10n.TvApp.Map.move
        strings.moveMapHint = L10n.TvApp.Map.moveHint
        strings.turnOn = Strings.turnOn
        strings.turnOff = Strings.turnOff
        strings.open = Strings.open
        strings.close = Strings.close
        strings.stop = Strings.stop
        strings.lock = Strings.lock
        strings.unlock = Strings.unlock
        strings.brightness = Strings.brightness
        strings.position = Strings.position
        strings.speed = Strings.speed
        strings.temperature = Strings.temperature
        strings.volume = Strings.volume
        strings.value = Strings.value
        strings.increase = Strings.increase
        strings.decrease = Strings.decrease
        strings.mute = Strings.mute
        strings.unmute = Strings.unmute
        strings.colorName = { color in
            switch color {
            case .red: L10n.TvApp.Color.red
            case .orange: L10n.TvApp.Color.orange
            case .yellow: L10n.TvApp.Color.yellow
            case .green: L10n.TvApp.Color.green
            case .teal: L10n.TvApp.Color.teal
            case .lightBlue: L10n.TvApp.Color.lightBlue
            case .blue: L10n.TvApp.Color.blue
            case .purple: L10n.TvApp.Color.purple
            case .pink: L10n.TvApp.Color.pink
            // Not among the colours a light is offered on the TV.
            default: color.rawValue
            }
        }
        strings.mediaControl = { control in
            switch control {
            case .turnOn: Strings.turnOn
            case .turnOff: Strings.turnOff
            case .shuffle: Strings.shuffle
            case .previousTrack: Strings.previous
            case .play: Strings.play
            case .pause: Strings.pause
            case .stop: Strings.stop
            case .nextTrack: Strings.next
            case .repeat: Strings.repeat
            }
        }
        return strings
    }
}
