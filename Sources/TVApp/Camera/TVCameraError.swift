/// Why a camera is not playing one way, after which the next is tried.
enum TVCameraError: Error {
    case noConnection
    case refused(String)
    case timedOut
}
