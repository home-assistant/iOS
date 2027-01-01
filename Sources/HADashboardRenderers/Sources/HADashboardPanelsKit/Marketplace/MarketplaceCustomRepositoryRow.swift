import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// A repository that was added from a link: its name, address and type. A swipe, or a long press,
/// takes it off the list, which an installed one says it cannot be.
struct MarketplaceCustomRepositoryRow: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.editMode) private var editMode
    let repository: MarketplaceRepository
    let onOpen: () -> Void
    let onRemove: () -> Void

    var body: some View {
        if editMode?.wrappedValue.isEditing == true {
            words
        } else {
            Button(action: onOpen) {
                words.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                if !repository.isInstalled {
                    // Without the destructive role, which would take the row away before the answer.
                    remove
                        .tint(.red)
                }
            }
            .contextMenu {
                if !repository.isInstalled {
                    remove
                }
            }
        }
    }

    private var remove: some View {
        Button(action: onRemove) {
            Label(strings.remove, systemSymbol: .trash)
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            Text(repository.name)
                .haFont(.body.weight(.medium))
                .haTextStyle(.primary)
            Text(repository.fullName)
                .haFont(.subheadline)
                .haTextStyle(.secondary)
            HStack(spacing: DesignSystem.Spaces.one) {
                HALabel(strings.name(of: repository.type), dense: true)
                if repository.isInstalled {
                    Text(strings.customRepositoriesRemoveInstalled)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAInsetList {
        MarketplaceCustomRepositoryRow(repository: MarketplaceRepository(
            id: "1", name: "Sun Extended", fullName: "nora-lindqvist/sun-extended", type: .integration
        )) {} onRemove: {}
        MarketplaceCustomRepositoryRow(repository: MarketplaceRepository(
            id: "2", name: "Door Chimes", fullName: "nora-lindqvist/door-chimes", type: .integration,
            isInstalled: true
        )) {} onRemove: {}
    }
}
