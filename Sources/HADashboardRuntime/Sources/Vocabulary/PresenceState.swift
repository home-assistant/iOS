/// Where a person or a tracked device is, when it is not in a zone with a name of its own: the
/// frontend's `FIXED_DOMAIN_STATES` for `person` and `device_tracker`.
public enum PresenceState: String, CaseIterable {
    case home
    case notHome = "not_home"
}
