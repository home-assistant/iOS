extension HADashboardCard {
    /// Whether the card is a web page in a frame, which a view that gives it all its room shows
    /// edge to edge.
    var framesAWebPage: Bool {
        if case .iframe = content {
            return true
        }
        return false
    }
}
