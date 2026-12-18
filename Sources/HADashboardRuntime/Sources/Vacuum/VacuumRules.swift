import HAVocabulary

/// What a vacuum can be asked to do now, read from its state and features: the frontend's helpers
/// in `data/vacuum.ts` and the start/pause rules of `more-info-vacuum`.
public struct VacuumRules {
    public let state: String
    public let features: Int

    public init(state: String, features: Int) {
        self.state = state
        self.features = features
    }

    private var known: VacuumState {
        VacuumState(state: state)
    }

    public func supports(_ feature: VacuumFeature) -> Bool {
        feature.isSupported(by: features)
    }

    public var isUnavailable: Bool {
        known == .unavailable
    }

    /// `isCleaning`: an older vacuum without states says `on`.
    public var isCleaning: Bool {
        known == .cleaning || known == .on
    }

    /// `canStop`.
    public var canStop: Bool {
        !isUnavailable && known != .docked && known != .off && known != .idle
    }

    /// `canReturnHome`.
    public var canReturnHome: Bool {
        !isUnavailable && known != .returning
    }

    /// One button starts and pauses, for a vacuum that can do either.
    public var hasStartPause: Bool {
        supports(.start) || supports(.pause)
    }

    /// An old vacuum with neither states nor a start: its one command toggles between the two.
    public var usesLegacyStartPause: Bool {
        !supports(.state) && !supports(.start)
    }

    /// Whether the start/pause button shows a pause now.
    public var showsPause: Bool {
        !usesLegacyStartPause && isCleaning && supports(.pause)
    }

    /// The service the start/pause button calls now.
    public var startPauseService: Service {
        if usesLegacyStartPause, supports(.pause) {
            return .startPause
        }
        return isCleaning ? .pause : .start
    }

    /// `_startPauseDisabled`: the legacy button always works, a pause always works while
    /// cleaning and a start whenever the vacuum is not, so only a vacuum out of reach disables it.
    public var isStartPauseDisabled: Bool {
        isUnavailable
    }
}
