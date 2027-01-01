/// Why a page could not do what it was asked: the server's words, when it said any.
public struct DashboardPanelError: Error, Equatable {
    public let message: String?

    public init(message: String?) {
        self.message = message
    }
}
