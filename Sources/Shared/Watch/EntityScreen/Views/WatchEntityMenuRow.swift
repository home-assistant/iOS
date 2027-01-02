import SwiftUI

/// One choice of a list: its name, its current value under it, and a check mark when it is the one.
struct WatchEntityMenuRow: View {
    let item: WatchEntityMenu.Item
    let onAction: (WatchEntityAction) -> Void

    func act() {
        onAction(item.action)
    }

    var body: some View {
        Button(action: act) {
            HStack(spacing: 8) {
                if let icon = item.icon {
                    WatchEntityIcon(icon: icon, size: 22).frame(width: 24)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: item.title)
                    if let value = item.value {
                        Text(verbatim: value).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if item.isSelected {
                    Image(systemSymbol: .checkmark).font(.body.weight(.semibold))
                }
            }
        }
    }
}

#Preview {
    List {
        WatchEntityMenuRow(
            item: .init(id: "fan", title: "Fan", value: "Auto", icon: .fanIcon, action: .refresh),
            onAction: { _ in }
        )
    }
}
