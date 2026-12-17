/// What a voice satellite is doing, in the order the frontend lists the states
/// (`FIXED_DOMAIN_STATES.assist_satellite`): a state's place decides its colour in a timeline.
public enum AssistSatelliteState: String, CaseIterable {
    case idle
    case listening
    case responding
    case processing
}
