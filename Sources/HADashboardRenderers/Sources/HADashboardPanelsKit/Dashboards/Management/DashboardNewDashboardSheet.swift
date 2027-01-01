import HADashboardUIKit
import SwiftUI

/// What a new dashboard starts as (`ha-dialog-new-dashboard`) in a sheet: empty, or one of the
/// dashboards the frontend generates, found by a search. A webpage asks for its address first, as
/// the frontend's strategy dialog does. Community dashboards are custom code of the web frontend
/// and are not offered.
struct DashboardNewDashboardSheet: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dismiss) private var dismiss
    @State private var filter = ""
    @State private var isConfiguringWebpage = false
    @State private var webpageURL = ""

    /// The map dashboard's name, which is the title it suggests.
    let mapTitle: String
    /// What was picked, with what a generated dashboard was configured with.
    let onSelect: (NewDashboardOption, [String: HADashboardValue]) -> Void

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    var body: some View {
        NavigationStack {
            HAInsetList {
                if filter.isEmpty {
                    Section {
                        row(.empty)
                    }
                }
                Section(filter.isEmpty ? strings.newHeadingDefault : "") {
                    ForEach(matches, id: \.self) { option in
                        row(option)
                    }
                }
            }
            .searchable(text: $filter, prompt: strings.searchDashboards)
            .navigationTitle(strings.newHeader)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
            .alert(strings.strategyWebpageTitle, isPresented: $isConfiguringWebpage) {
                TextField(strings.webpageURL, text: $webpageURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button(allStrings.common.next) {
                    select(.webpage, options: ["url": .string(webpageURL)])
                }
                Button(allStrings.common.cancel, role: .cancel) {}
            }
        }
    }

    /// The generated dashboards a search finds, by their type, name or description.
    private var matches: [NewDashboardOption] {
        NewDashboardOption.strategies.filter { option in
            filter.isEmpty || [option.rawValue, name(of: option), description(of: option)].contains {
                $0.range(of: filter, options: [.caseInsensitive, .diacriticInsensitive]) != nil
            }
        }
    }

    private func row(_ option: NewDashboardOption) -> some View {
        Button {
            if option.requiresConfiguration {
                isConfiguringWebpage = true
            } else {
                select(option, options: [:])
            }
        } label: {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name(of: option))
                        .haTextStyle(.primary)
                    Text(description(of: option))
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            } icon: {
                MaterialDesignIconsImage(icon: icon(of: option), size: 24)
            }
        }
    }

    private func select(_ option: NewDashboardOption, options: [String: HADashboardValue]) {
        dismiss()
        onSelect(option, options)
    }

    private func name(of option: NewDashboardOption) -> String {
        switch option {
        case .empty: strings.createEmpty
        case .overviewLegacy: strings.strategyOverviewLegacyTitle
        case .map: mapTitle
        case .webpage: strings.strategyWebpageTitle
        }
    }

    private func description(of option: NewDashboardOption) -> String {
        switch option {
        case .empty: strings.createEmptyDescription
        case .overviewLegacy: strings.strategyOverviewLegacyDescription
        case .map: strings.strategyMapDescription
        case .webpage: strings.strategyWebpageDescription
        }
    }

    private func icon(of option: NewDashboardOption) -> MaterialDesignIcons {
        switch option {
        case .empty: .viewDashboardOutlineIcon
        case .overviewLegacy: .viewDashboardIcon
        case .map: .mapIcon
        case .webpage: .webIcon
        }
    }
}

#Preview {
    DashboardNewDashboardSheet(mapTitle: "Map") { _, _ in }
}
