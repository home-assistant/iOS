import CoreBluetooth
import Improv_iOS
import NetworkExtension
import Shared
import SwiftUI

struct ImprovDiscoverView<Manager>: View where Manager: ImprovManagerProtocol {
    enum ViewState: Equatable {
        case empty
        case list
        case loading(_ message: String)
        case success
        case failure(_ message: String)

        /// Whether the flow has ended, one way or the other, and waits for the user to continue.
        var isOutcome: Bool {
            switch self {
            case .success, .failure:
                return true
            case .empty, .list, .loading:
                return false
            }
        }
    }

    @StateObject private var improvManager: Manager
    private let deviceName: String?

    @State private var state: ViewState = .empty

    @State private var ssid = ""
    @State private var password = ""
    @State private var showWifiAlert = false

    /// Device which is currently selected for connection and wifi operations
    @State private var selectedPeripheral: CBPeripheral?
    @State private var readyToSendWifiCredentials = false
    /// The flow lives in a system sheet over a transparent host; closing the sheet closes the host.
    @State private var isSheetPresented = false
    @Environment(\.dismiss) private var dismiss

    /// Redirect user to integrations page based on urlPath received from Improv
    private let redirectRequest: (_ urlPath: String) -> Void

    // swiftlint: disable force_cast
    init(
        improvManager: any ImprovManagerProtocol,
        deviceName: String?,
        redirectRequest: @escaping (_ urlPath: String) -> Void
    ) {
        self._improvManager = .init(wrappedValue: improvManager as! Manager)
        self.deviceName = deviceName
        self.redirectRequest = redirectRequest
    }

    var body: some View {
        Color.clear
            .onAppear {
                isSheetPresented = true
            }
            .sheet(isPresented: $isSheetPresented, onDismiss: dismiss.callAsFunction) {
                NavigationStack {
                    content
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                CloseButton(size: .medium) {
                                    closeSheet()
                                }
                            }
                        }
                }
                .animation(.default, value: state)
                .onAppear {
                    if improvManager.bluetoothState == .poweredOn {
                        improvManager.scan()
                    }
                }
                .onDisappear {
                    improvManager.stopScan()
                    disconnectSelectedPeripheral()
                }
                .onChange(of: improvManager.bluetoothState) { newValue in
                    if newValue == .poweredOn {
                        improvManager.scan()
                    }
                }
                .onChange(of: state) { _ in
                    if state == .success {
                        notifyFrontend()
                    }
                }
                .onChange(of: improvManager.deviceState) { newValue in
                    switch newValue {
                    case .authorizationRequired:
                        state = .loading(CoreStrings.componentImprovBleConfigProgressAuthorize)
                    case .authorized:
                        guard readyToSendWifiCredentials else { return }
                        state = .loading(L10n.Improv.ConnectionState.authorized)
                        // Sending wifi credentials to device
                        authenticate()
                    case .provisioned:
                        state = .success
                    case .provisioning:
                        state = .loading(L10n.Improv.ConnectionState.provisioning)
                    case .none:
                        break
                    }
                }
                .onChange(of: improvManager.errorState) { newValue in
                    switch newValue {
                    case .noError:
                        break
                    case .invalidRPCPacket:
                        state = .failure(L10n.Improv.ErrorState.invalidRpcPacket)
                    case .unknownCommand:
                        state = .failure(L10n.Improv.ErrorState.unknownCommand)
                    case .unableToConnect:
                        state = .failure(L10n.Improv.ErrorState.unableToConnect)
                        readyToSendWifiCredentials = false
                    case .notAuthorized:
                        state = .failure(L10n.Improv.ErrorState.notAuthorized)
                    case .unknown:
                        state = .failure(L10n.Improv.ErrorState.unknown)
                    case .none:
                        break
                    }
                }
                .onChange(of: improvManager.connectedDevice) { newValue in
                    // The device may drop the connection itself once it is done: the outcome stays on screen.
                    if newValue == nil, state.isOutcome { return }
                    if newValue == nil || selectedPeripheral == nil {
                        state = .list
                    } else if newValue?.identifier == selectedPeripheral?.identifier {
                        state = .loading(L10n.Improv.State.connected)
                    }
                }
                .onChange(of: improvManager.foundDevices) { newValue in
                    guard let deviceName, selectedPeripheral == nil else { return }
                    if let device = newValue.first(where: { $0.value.name == deviceName })?.value {
                        selectPeripheral(device)
                    } else if state == .empty {
                        state = .list
                    }
                }
                .alert(L10n.Improv.Wifi.Alert.title, isPresented: $showWifiAlert) {
                    TextField(L10n.Improv.Wifi.Alert.ssidPlaceholder, text: $ssid)
                        .textInputAutocapitalization(.never)
                    SecureField(L10n.Improv.Wifi.Alert.passwordPlaceholder, text: $password)
                    Button(L10n.Improv.Wifi.Alert.connectButton, action: connectToDevice)
                    Button(L10n.Improv.Wifi.Alert.cancelButton, role: .cancel) {
                        cancelWifiInput()
                    }
                } message: {
                    Text(verbatim: L10n.Improv.Wifi.Alert.description)
                }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
    }

    private var content: some View {
        VStack {
            switch state {
            case .empty:
                // Nothing visible while auto connecting
                loadingView("")
            case .list:
                devicesList
            case let .loading(message):
                loadingView(message)
                    .padding(.horizontal, DesignSystem.Spaces.two)
            case .success:
                successView
                    .padding(.horizontal, DesignSystem.Spaces.two)
            case let .failure(message):
                ImprovFailureView(message: message) {
                    if let selectedPeripheral {
                        improvManager.disconnectFromDevice(selectedPeripheral)
                        state = .list
                    }
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
            }
        }
    }

    private func notifyFrontend() {
        Current.sceneManager.webViewControllerPromise.done { controller in
            _ = controller.webViewExternalMessageHandler.sendExternalBus(message: .init(
                command: WebViewExternalBusOutgoingMessage.improvDiscoveredDeviceSetupDone.rawValue
            ))
        }
    }

    private func selectPeripheral(_ peripheral: CBPeripheral) {
        selectedPeripheral = peripheral

        // This only works if location permission is permitted
        Task { @MainActor in
            if let ssid = await Current.connectivity.currentWiFiSSID() {
                self.ssid = ssid
            }
        }
        showWifiAlert = true
        state = .loading(L10n.Improv.State.connecting)
    }

    @ViewBuilder
    private var devicesList: some View {
        List {
            Section(content: {
                if improvManager.foundDevices.isEmpty {
                    VStack {}
                }
                ForEach(improvManager.foundDevices.keys.sorted(), id: \.self) { peripheralKey in
                    if let peripheral = improvManager.foundDevices[peripheralKey] {
                        Button {
                            selectPeripheral(peripheral)
                        } label: {
                            Text(peripheral.name ?? peripheral.identifier.uuidString)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .foregroundStyle(Color(uiColor: .label))
                        }
                    }
                }
            }, header: {
                HStack(spacing: DesignSystem.Spaces.two) {
                    Text(verbatim: L10n.Improv.List.title)
                        .textCase(.uppercase)
                        .font(.footnote)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .multilineTextAlignment(.center)
                    ProgressView()
                        .progressViewStyle(.circular)
                        .listRowBackground(Color.clear)
                    Spacer()
                }
            })
        }
        .scrollContentBackground(.hidden)
    }

    private func connectToDevice() {
        guard let selectedPeripheral else {
            Current.Log.error("No peripheral selected")
            return
        }
        readyToSendWifiCredentials = true
        improvManager.connectToDevice(selectedPeripheral)
    }

    private func authenticate() {
        state = .loading(L10n.Improv.State.connecting)
        if let error = improvManager.sendWifi(ssid: ssid, password: password) {
            Current.Log.error("Failed to send wifi credentials to Improv device, error: \(error)")
        }
    }

    @ViewBuilder
    private func loadingView(_ message: String) -> some View {
        VStack(spacing: DesignSystem.Spaces.four) {
            Spacer()
            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(.init(floatLiteral: 1.8))
            Text(message)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .lineLimit(nil)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }

    @ViewBuilder
    private var successView: some View {
        ImprovSuccessView {
            let improvResultDomain = URL(string: improvManager.lastResult?.first ?? "")?.queryItems?["domain"] ?? ""
            let redirectPath = "/config/integrations/dashboard/add?domain=" + improvResultDomain
            redirectRequest(redirectPath)
            closeSheet()
        }
    }

    private func cancelWifiInput() {
        disconnectSelectedPeripheral()
        closeSheet()
    }

    private func closeSheet() {
        isSheetPresented = false
    }

    private func disconnectSelectedPeripheral() {
        guard let selectedPeripheral else { return }
        improvManager.disconnectFromDevice(selectedPeripheral)
        self.selectedPeripheral = nil
    }
}

#Preview {
    ImprovDiscoverView<ImprovManager>(
        improvManager: ImprovManager.shared,
        deviceName: "12345",
        redirectRequest: { _ in }
    )
}
