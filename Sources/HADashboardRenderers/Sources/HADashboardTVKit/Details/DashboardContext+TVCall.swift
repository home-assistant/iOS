#if os(tvOS)
extension DashboardContext {
    func run(_ call: TVEntityControl.Call, entityId: String) {
        callService(domain: call.domain, service: call.service, entityId: entityId, data: call.data)
    }
}
#endif
