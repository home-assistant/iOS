#if os(macOS)
import SFSafeSymbols
import Shared
import SwiftUI

/// Asks for the address of the user's server.
struct MacServerAddressView: View {
    @State private var address: String
    private let onConnect: (URL) -> Void

    init(address: String, onConnect: @escaping (URL) -> Void) {
        _address = State(initialValue: address)
        self.onConnect = onConnect
    }

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            Image(systemSymbol: .house)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(L10n.Onboarding.ManualUrlEntry.title)
                .font(.title.bold())
            HStack {
                TextField(L10n.Onboarding.ManualSetup.TextField.placeholder, text: $address)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 320)
                    .onSubmit(connect)
                Button(L10n.Onboarding.ManualUrlEntry.PrimaryAction.title, action: connect)
                    .keyboardShortcut(.defaultAction)
                    .disabled(MacServerAddress.url(from: address) == nil)
            }
        }
        .padding(DesignSystem.Spaces.four)
    }

    private func connect() {
        guard let url = MacServerAddress.url(from: address) else { return }
        onConnect(url)
    }
}

#Preview {
    MacServerAddressView(address: "") { _ in }
}
#endif
