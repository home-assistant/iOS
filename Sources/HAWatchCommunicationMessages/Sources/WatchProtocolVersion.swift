import Foundation

/// Version of the watch↔iPhone message protocol, stamped into every message envelope so a
/// receiver can branch on the sender's capabilities instead of relying purely on defensive
/// decoding.
///
/// History:
/// - (absent) — builds that predate versioning; treat as the lowest capability.
/// - 1 — first versioned protocol (2026-07).
/// - 2 — the phone performs HTTP requests relayed from the watch (`httpRequest`).
/// - 3 — the watch speaks Assist answers itself (`assistOnDeviceTTS`).
/// - 4 — the watch reads the Assist responses the phone hands back in its `pong` (`PongPayload`).
/// - 5 — the watch streams Assist recordings while they are made (`assistAudioStreamStart`).
/// - 7 — the watch repeats its answer to a sign-in it is sent again (`watchSignIn`).
/// - 8 — the phone cuts a relayed list of states down to the entities the watch names (`stateEntityIds`).
public enum WatchProtocolVersion {
    public static let current = 8

    /// The version the phone must be at before the watch relays an HTTP request to it. An older
    /// phone drops the unknown identifier without replying, so relaying to one would cost a full
    /// reply timeout per request before falling back.
    public static let httpRelay = 2

    /// The version the watch must be at before the phone skips server speech in favour of
    /// `assistOnDeviceTTS`. An older watch drops the unknown identifier, so it would stay silent.
    public static let assistOnDeviceTTS = 3

    /// The version the watch must be at before the phone keeps an Assist response it could not push
    /// for the watch's next `pong`. An older watch ignores what a `pong` carries.
    public static let assistResponsesInPong = 4

    /// The version the phone must be at before the watch streams an Assist recording to it. An older
    /// phone drops the unknown identifiers, so the watch uploads the finished recording instead.
    public static let assistAudioStream = 5

    /// The version the watch must be at before the phone streams it the Assist response as it is
    /// written, and tells it when the run ended and whether to listen again. An older watch drops
    /// the unknown identifiers, so it would only waste messages. The watch waits for the run's end
    /// only from a phone at this version.
    public static let assistStreamedResponse = 6

    /// The version the watch must be at before the phone soon sends it a sign-in again that it did not
    /// answer. An older watch uses the authorization code a second time, which the server refuses.
    public static let repeatedSignInAnswer = 7

    /// The version the phone must be at before the watch asks it for the states of the entities it names.
    /// An older phone ignores the names and answers with every state, which never fits back.
    public static let stateDigest = 8
}
