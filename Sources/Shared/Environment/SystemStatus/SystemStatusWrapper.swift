#if os(iOS)
import AVFoundation
import CFNetwork
import EventKit
import Foundation
import HAKit
#if !targetEnvironment(macCatalyst)
import MediaPlayer
#endif
import UIKit

/// The system state behind the Labs sensors, each behind a closure the tests can replace.
public class SystemStatusWrapper {
    public var thermalState: () -> ProcessInfo.ThermalState = { ProcessInfo.processInfo.thermalState }
    public var timeZone: () -> TimeZone = { TimeZone.current }
    public var locale: () -> Locale = { Locale.current }

    public lazy var networkPathMonitor = NetworkPathMonitor()
    /// `nil` until the network path has been evaluated once.
    public lazy var networkPath: () -> NetworkPathStatus? = { [weak self] in self?.networkPathMonitor.status }
    public var isVPNActive: () -> Bool = SystemStatusWrapper.readIsVPNActive
    public var localIPAddresses: () -> [LocalIPAddress] = LocalIPAddress.current

    /// Read on the main thread. `nil` where there is no app to ask, such as an extension.
    public var userInterfaceStyle: () -> UIUserInterfaceStyle? = {
        guard let application = Current.application?() else { return nil }
        let scene = application.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        return scene?.traitCollection.userInterfaceStyle
    }

    /// Posted when the app's CarPlay scene connects or disconnects.
    public static let carPlaySceneDidChangeNotification = Notification.Name("HACarPlaySceneDidChange")

    private let carPlaySceneConnected = HAProtected<Bool>(value: false)

    /// Whether the app's CarPlay scene is connected, which is only the case once the app has been
    /// opened on the car's screen during this drive.
    public lazy var isCarPlaySceneConnected: () -> Bool = { [weak self] in
        self?.carPlaySceneConnected.read { $0 } ?? false
    }

    /// Called by the CarPlay scene as it connects and disconnects.
    public func setCarPlaySceneConnected(_ isConnected: Bool) {
        carPlaySceneConnected.mutate { $0 = isConnected }
        NotificationCenter.default.post(name: Self.carPlaySceneDidChangeNotification, object: self)
    }

    public var audioOutputs: () -> [AudioRouteOutput] = {
        AVAudioSession.sharedInstance().currentRoute.outputs.map {
            AudioRouteOutput(portType: $0.portType, name: $0.portName)
        }
    }

    public var calendarAuthorizationStatus: () -> EKAuthorizationStatus = {
        EKEventStore.authorizationStatus(for: .event)
    }

    public lazy var isCalendarAuthorized: () -> Bool = { [weak self] in
        // `.fullAccess` from iOS 17 has the value `.authorized` had before, so one comparison covers both.
        self?.calendarAuthorizationStatus().rawValue == EKAuthorizationStatus.authorized.rawValue
    }

    /// Asks for full access to the calendars, calling back once the user answered.
    public lazy var requestCalendarAccess: (@escaping () -> Void) -> Void = { [eventStore] completion in
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToEvents { _, _ in completion() }
        } else {
            eventStore.requestAccess(to: .event) { _, _ in completion() }
        }
    }

    /// The next timed event across every calendar, starting no later than `before`, including one
    /// already under way. All-day events are left out: they would stand in front of every other
    /// event of their day.
    public lazy var nextCalendarEvent: (_ now: Date, _ before: Date) -> CalendarEventSummary? = {
        [weak self] now, before in
        guard let self else { return nil }
        let predicate = eventStore.predicateForEvents(withStart: now, end: before, calendars: nil)
        return Self.nextEvent(in: eventStore.events(matching: predicate), now: now)
    }

    /// The first event that hasn't ended and isn't all-day. Internal for the tests.
    static func nextEvent(in events: [EKEvent], now: Date) -> CalendarEventSummary? {
        events
            .filter { !$0.isAllDay && $0.endDate > now }
            .min { $0.startDate < $1.startDate }
            .map {
                CalendarEventSummary(
                    title: $0.title ?? "",
                    start: $0.startDate,
                    end: $0.endDate,
                    location: $0.location,
                    calendarName: $0.calendar?.title
                )
            }
    }

    /// Shared with the permission request, since a store only sees what was granted after it was made
    /// if it is told to reset.
    public lazy var eventStore = EKEventStore()

    #if !targetEnvironment(macCatalyst)
    /// Read on the main thread. `nil` where there is no app to ask, such as an extension.
    public var interfaceOrientation: () -> UIInterfaceOrientation? = {
        guard let application = Current.application?() else { return nil }
        let scene = application.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        return scene?.interfaceOrientation
    }

    /// Read on the main thread. `nil` where there is no app to ask, such as an extension.
    public var isProtectedDataAvailable: () -> Bool? = {
        Current.application?().isProtectedDataAvailable
    }

    public lazy var phoneCallObserver = PhoneCallObserver()
    public lazy var phoneCalls: () -> [PhoneCallState] = { [weak self] in self?.phoneCallObserver.calls ?? [] }

    public var watchState: () -> HAWatchConnectivity.WatchState = {
        WatchConnectivityManager.shared.lastKnownWatchState
    }

    public var isWatchReachable: () -> Bool = {
        WatchConnectivityManager.shared.currentReachability == .immediatelyReachable
    }

    public var mediaLibraryAuthorizationStatus: () -> MPMediaLibraryAuthorizationStatus = {
        MPMediaLibrary.authorizationStatus()
    }

    public lazy var isMediaLibraryAuthorized: () -> Bool = { [weak self] in
        self?.mediaLibraryAuthorizationStatus() == .authorized
    }

    /// Asks for access to the media library, calling back once the user answered.
    public var requestMediaLibraryAccess: (@escaping () -> Void) -> Void = { completion in
        MPMediaLibrary.requestAuthorization { _ in completion() }
    }

    /// Read on the main thread, where the Music player has to be used.
    public var nowPlaying: () -> NowPlayingItem = {
        let player = MPMusicPlayerController.systemMusicPlayer
        let item = player.nowPlayingItem
        return NowPlayingItem(
            playbackState: SystemStatusWrapper.description(of: player.playbackState),
            title: item?.title,
            artist: item?.artist,
            album: item?.albumTitle,
            duration: item?.playbackDuration
        )
    }

    static func description(of state: MPMusicPlaybackState) -> String {
        switch state {
        case .playing: return "playing"
        case .paused: return "paused"
        case .stopped: return "stopped"
        case .interrupted: return "interrupted"
        case .seekingForward, .seekingBackward: return "seeking"
        @unknown default: return "unknown"
        }
    }
    #endif

    public init() {}

    /// A VPN shows up as an interface with its own proxy settings, which is the only trace of one an
    /// app can see. Interfaces that are always there, such as the `utun` ones iCloud uses, have none.
    static func readIsVPNActive() -> Bool {
        let settings = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any]
        let scoped = settings?["__SCOPED__"] as? [String: Any] ?? [:]
        return scoped.keys.contains(where: isVPNInterface(named:))
    }

    static func isVPNInterface(named name: String) -> Bool {
        ["tap", "tun", "ppp", "ipsec", "utun"].contains { name.hasPrefix($0) }
    }
}
#endif
