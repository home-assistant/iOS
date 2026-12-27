import HADashboardPanelsKit
import SFSafeSymbols
import SwiftUI

/// A row an integration adds to a page of the settings (a `DeviceAction`, a button of the
/// integration's page): one with an address pushes the page the host draws for it, or says the
/// page has no native version; any other is the caller's to do. What the frontend draws as a
/// warning is drawn as one that takes something away.
struct IntegrationElementRow: View {
    @Environment(\.dashboardConfigDestination) private var destination
    let title: String
    let symbol: SFSymbol
    var isWarning = false
    /// Where the row leads, for one that leads to a page.
    var address: String?
    /// What a tap on a row with an address does when the host does not draw its page.
    let onUnavailable: () -> Void
    /// What a tap on a row without an address does.
    var perform: () -> Void = {}

    init(
        title: String,
        symbol: SFSymbol,
        isWarning: Bool = false,
        address: String? = nil,
        onUnavailable: @escaping () -> Void,
        perform: @escaping () -> Void = {}
    ) {
        self.title = title
        self.symbol = symbol
        self.isWarning = isWarning
        self.address = address
        self.onUnavailable = onUnavailable
        self.perform = perform
    }

    /// The row of something an integration offers to do with a device.
    init(action: IntegrationDeviceBlockAction, onUnavailable: @escaping () -> Void, perform: @escaping () -> Void) {
        let address: String? = if case let .link(address) = action.kind { address } else { nil }
        self.init(
            title: action.title,
            symbol: action.symbol,
            isWarning: action.isWarning,
            address: address,
            onUnavailable: onUnavailable,
            perform: perform
        )
    }

    var body: some View {
        if let address, let page = destination(address) {
            NavigationLink {
                page
            } label: {
                label
            }
        } else if address != nil {
            Button(action: onUnavailable) {
                label
            }
        } else {
            Button(role: isWarning ? .destructive : nil, action: perform) {
                label
            }
        }
    }

    private var label: some View {
        Label(title, systemSymbol: symbol)
            .haThemedFont()
    }
}

#Preview {
    NavigationStack {
        List {
            IntegrationElementRow(
                title: "Zigbee settings",
                symbol: .gearshape,
                address: "/config/zha",
                onUnavailable: {}
            )
            IntegrationElementRow(title: "Remove", symbol: .trash, isWarning: true, onUnavailable: {})
        }
    }
}
