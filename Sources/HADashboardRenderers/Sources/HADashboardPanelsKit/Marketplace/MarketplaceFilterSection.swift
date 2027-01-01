import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// What a list can be narrowed down to by one thing: a row for each choice, ticked while it is picked.
struct MarketplaceFilterSection<Value: Hashable>: View {
    struct Option: Identifiable {
        let id: Value
        let name: String
        /// Whether it is a part of the choice above it.
        var isPart = false
    }

    let title: String
    let options: [Option]
    @Binding var selection: [Value]

    var body: some View {
        Section {
            ForEach(options) { option in
                let isSelected = selection.contains(option.id)
                Button {
                    if isSelected {
                        selection.removeAll { $0 == option.id }
                    } else {
                        selection.append(option.id)
                    }
                } label: {
                    HStack {
                        Text(option.name)
                            .haFont(.body)
                            .haTextStyle(.primary)
                            .padding(.leading, option.isPart ? DesignSystem.Spaces.two : 0)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemSymbol: .checkmark)
                            .haFont(.body.weight(.semibold))
                            .foregroundStyle(Color.haPrimary)
                            .opacity(isSelected ? 1 : 0)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        } header: {
            MarketplaceListHeader(title: title)
        }
    }
}

#Preview {
    HAInsetList {
        MarketplaceFilterSection(
            title: "Category",
            options: [.init(id: "energy", name: "Energy"), .init(id: "energy.solar", name: "Solar", isPart: true)],
            selection: .constant(["energy"])
        )
    }
}
