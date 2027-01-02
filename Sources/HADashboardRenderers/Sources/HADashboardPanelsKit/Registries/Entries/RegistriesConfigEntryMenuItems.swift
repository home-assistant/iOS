import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// What the menu of one integration's entry holds (`ha-config-entry-row`'s menu), for a `Menu` to
/// show: reload, rename, copy the id, the sub-entries, then diagnostics, reconfigure, system
/// options, enable or disable, and delete. What is chosen is the model's to do, which lives
/// outside the menu.
struct RegistriesConfigEntryMenuItems: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var model: RegistriesConfigEntryActionsModel
    let entry: ConfigEntry

    var body: some View {
        let actions = model.actions(for: entry)
        Section {
            ForEach(actions.filter { !$0.isBelowDivider }, id: \.self) { action in
                button(action)
            }
        }
        let subentries = model.subentries[entry.entryId] ?? []
        if !subentries.isEmpty {
            Section {
                ForEach(subentries) { subentry in
                    Menu(subentry.title) {
                        Button {
                            model.rename(subentry, of: entry)
                        } label: {
                            Label(strings.entries.action(.rename), systemSymbol: .pencil)
                        }
                        Button(role: .destructive) {
                            model.delete(subentry, of: entry)
                        } label: {
                            Label(strings.entries.action(.delete), systemSymbol: .trash)
                        }
                    }
                }
            }
        }
        Section {
            ForEach(actions.filter(\.isBelowDivider), id: \.self) { action in
                button(action)
            }
        }
    }

    private func button(_ action: RegistriesConfigEntryAction) -> some View {
        Button(role: action.isDestructive ? .destructive : nil) {
            model.perform(action, on: entry)
        } label: {
            Label(strings.entries.action(action), systemSymbol: symbol(of: action))
        }
        .disabled(model.isSending)
    }

    private func symbol(of action: RegistriesConfigEntryAction) -> SFSymbol {
        switch action {
        case .reload: .arrowClockwise
        case .rename: .pencil
        case .copy: .docOnDoc
        case .diagnostics: .squareAndArrowDown
        case .reconfigure: .wrenchAndScrewdriver
        case .systemOptions: .gearshape
        case .enable: .playCircle
        case .disable: .stopCircle
        case .delete: .trash
        }
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    let model = RegistriesConfigEntryActionsModel(host: host, entryId: "hue")
    return Menu("Hue Bridge") {
        RegistriesConfigEntryMenuItems(
            model: model,
            entry: ConfigEntry(entryId: "hue", domain: "hue", title: "Hue Bridge")
        )
    }
    .task {
        await model.load()
    }
}
