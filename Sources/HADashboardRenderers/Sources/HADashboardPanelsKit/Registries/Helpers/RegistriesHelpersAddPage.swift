import HADashboardUIKit
import SwiftUI

/// `/config/helpers/add?domain=<domain>`: the form of a helper the frontend draws itself, the
/// config flow of any other helper, and the list of helpers to create when no domain is given.
///
/// It is shown in a navigation stack of its own, in a sheet, or pushed on one.
public struct RegistriesHelpersAddPage<Host: DashboardRegistriesHost>: View {
    @ObservedObject private var host: Host
    @State private var picked: HelperDomain?
    private let domain: String?
    private let isPushed: Bool
    private let onFinish: () -> Void

    /// - Parameters:
    ///   - domain: The address's `domain`, as written.
    ///   - isPushed: Whether the page is pushed on a stack, whose back button then leaves it.
    ///   - onFinish: Called once a helper was made, for a list of them to be read again.
    public init(host: Host, domain: String?, isPushed: Bool = false, onFinish: @escaping () -> Void = {}) {
        self.host = host
        self.domain = domain
        self.isPushed = isPushed
        self.onFinish = onFinish
    }

    public var body: some View {
        if let domain, !domain.isEmpty {
            if let helper = HelperDomain(rawValue: domain) {
                RegistriesHelperFormPage(host: host, domain: helper, onDone: onFinish)
            } else {
                DashboardDataEntryFlowPage(host: host, start: .config(handler: domain), isPushed: isPushed) { ended in
                    if ended != nil {
                        onFinish()
                    }
                }
            }
        } else {
            DashboardCreateHelperPage(host: host, isPushed: isPushed, onFormHelper: { helper in
                picked = HelperDomain(rawValue: helper.domain)
                return picked != nil
            }, onFinish: { _ in onFinish() })
                .navigationDestination(isPresented: Binding(get: { picked != nil }, set: { if !$0 { picked = nil } })) {
                    if let picked {
                        RegistriesHelperFormPage(host: host, domain: picked, onDone: onFinish)
                            .modifier(host.surroundings())
                            .environment(\.registriesIsPushed, true)
                    }
                }
        }
    }
}

#Preview("Form helper") {
    NavigationStack {
        RegistriesHelpersAddPage(host: DashboardRegistriesPreviewHost(), domain: "timer")
    }
}

#Preview("No domain") {
    NavigationStack {
        RegistriesHelpersAddPage(host: DashboardRegistriesPreviewHost(), domain: nil)
    }
}
