import HADevicePairing
import SFSafeSymbols
import Shared
import SwiftUI

/// Signs the watch in with its iPhone: the code to scan, and then how it goes.
struct WatchSignInView: View {
    @ObservedObject private var model: WatchSignInModel
    @ObservedObject private var status: WatchSignInStatus
    private let onDone: () -> Void

    /// How long everything being done is shown for.
    private static let completionDelay: Duration = .seconds(2)

    @MainActor
    init(
        model: WatchSignInModel? = nil,
        status: WatchSignInStatus = .shared,
        onDone: @escaping () -> Void
    ) {
        self.model = model ?? .shared
        self.status = status
        self.onDone = onDone
    }

    var body: some View {
        // Not a group, which would hand what is done on appearing to each state's view.
        ZStack {
            switch model.state {
            case let .code(matrix):
                GeometryReader { geometry in
                    ScrollView {
                        VStack(spacing: DesignSystem.Spaces.half) {
                            if let matrix {
                                QRMatrixView(matrix)
                                    .accessibilityElement()
                                    .accessibilityLabel(Text(verbatim: L10n.Watch.SignIn.Code.label))
                                    .accessibilityAddTraits(.isImage)
                            } else {
                                ProgressView()
                            }
                            Text(verbatim: L10n.Watch.SignIn.Code.scan)
                                .font(.footnote)
                                .fixedSize()
                        }
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        Text(verbatim: L10n.Watch.SignIn.Code.steps)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .ignoresSafeArea(edges: .bottom)
            case let .signingIn(serverName):
                VStack(spacing: DesignSystem.Spaces.one) {
                    ProgressView()
                        .fixedSize()
                    Text(verbatim: L10n.Watch.SignIn.signingIn(serverName))
                        .font(.headline)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)
            case .servers:
                List {
                    ForEach(status.servers, id: \.identifier) { server in
                        WatchSignInServerRow(
                            name: server.info.name,
                            state: status.state(of: server),
                            isWaitingForPhone: true
                        )
                    }
                    Button {
                        onDone()
                    } label: {
                        Text(verbatim: L10n.doneLabel)
                            .frame(maxWidth: .infinity)
                    }
                }
                .task(id: status.isComplete) {
                    guard status.isComplete else { return }
                    try? await Task.sleep(for: Self.completionDelay)
                    if !Task.isCancelled {
                        onDone()
                    }
                }
            case let .failed(message):
                ScrollView {
                    VStack(spacing: DesignSystem.Spaces.one) {
                        Image(systemSymbol: .exclamationmarkTriangleFill)
                            .font(.title2)
                            .foregroundStyle(.orange)
                            .accessibilityHidden(true)
                        Text(verbatim: L10n.Watch.SignIn.Failed.title)
                            .font(.headline)
                        Text(verbatim: message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button {
                            model.showCode()
                        } label: {
                            Text(verbatim: L10n.Watch.Sync.retry)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                }
            }
        }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}

#Preview {
    WatchSignInView(onDone: {})
}
