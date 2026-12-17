import HAModels

/// What a vacuum can be asked to do now, read from its state and features: the frontend's helpers
/// in `data/vacuum.ts` and the start/pause rules of `more-info-vacuum`.
struct VacuumRules {
    let state: String
    let features: Int

    private var known: VacuumState {
        VacuumState(state: state)
    }

    func supports(_ feature: VacuumFeature) -> Bool {
        feature.isSupported(by: features)
    }

    var isUnavailable: Bool {
        known == .unavailable
    }

    /// `isCleaning`: an older vacuum without states says `on`.
    var isCleaning: Bool {
        known == .cleaning || known == .on
    }

    /// `canStop`.
    var canStop: Bool {
        !isUnavailable && known != .docked && known != .off && known != .idle
    }

    /// `canReturnHome`.
    var canReturnHome: Bool {
        !isUnavailable && known != .returning
    }

    /// One button starts and pauses, for a vacuum that can do either.
    var hasStartPause: Bool {
        supports(.start) || supports(.pause)
    }

    /// An old vacuum with neither states nor a start: its one command toggles between the two.
    var usesLegacyStartPause: Bool {
        !supports(.state) && !supports(.start)
    }

    /// Whether the start/pause button shows a pause now.
    var showsPause: Bool {
        !usesLegacyStartPause && isCleaning && supports(.pause)
    }

    /// The service the start/pause button calls now.
    var startPauseService: Service {
        if usesLegacyStartPause, supports(.pause) {
            return .startPause
        }
        return isCleaning ? .pause : .start
    }

    /// `_startPauseDisabled`: the legacy button always works, a pause always works while
    /// cleaning and a start whenever the vacuum is not, so only a vacuum out of reach disables it.
    var isStartPauseDisabled: Bool {
        isUnavailable
    }
}
