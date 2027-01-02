import HADashboardPanelsKit
import Shared
import SwiftUI

/// What is known of a serial port (`dialog-serial-port-info`), in a sheet under the system's bar:
/// its paths, what the device on it says of itself, and its USB ids. The bar's button copies the
/// port as JSON.
struct SerialPortInfoView: View {
    let port: SerialPort
    /// Counts the copies, for each to say so for its full time.
    @State private var copies = 0
    @State private var isCopied = false

    private enum Constants {
        static let toastDuration: Duration = .seconds(3)
    }

    var body: some View {
        HAInsetList {
            ForEach(SerialPortField.allCases, id: \.self) { field in
                if let value = field.value(of: port) {
                    LabeledContent(field.title) {
                        Text(value)
                            .textSelection(.enabled)
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigSerialPortInformation)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    UIPasteboard.general.string = SerialPortInfoText.json(port)
                    copies += 1
                } label: {
                    Label(FrontendStrings.uiCommonCopy, systemSymbol: .docOnDoc)
                }
            }
        }
        .overlay(alignment: .bottom) {
            if isCopied {
                HAToast(FrontendStrings.uiCommonCopiedClipboard)
                    .padding(DesignSystem.Spaces.two)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.default, value: isCopied)
        .task(id: copies) {
            guard copies > 0 else {
                return
            }
            isCopied = true
            try? await Task.sleep(for: Constants.toastDuration)
            if !Task.isCancelled {
                isCopied = false
            }
        }
    }
}

#Preview {
    NavigationStack {
        if let port = SerialPort.list(from: DashboardSerialPreviewServer().ports).first {
            SerialPortInfoView(port: port)
        }
    }
}
