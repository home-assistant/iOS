import HADashboardUIKit
import SwiftUI

/// The server's log file as it is written (`error-log-card`), pushed from the logs page: its last
/// lines, newest at the bottom, selectable.
struct DashboardRawLogView<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject var host: Host
    @State private var state = DashboardSystemLoadState<[String]>.loading

    /// How many of the last lines are shown, as the frontend's default.
    private static var lineCount: Int {
        500
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        Group {
            switch state {
            case let .loaded(lines):
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 2) {
                            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                                Text(line)
                                    .haFont(.caption.monospaced())
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .id(index)
                            }
                        }
                        .textSelection(.enabled)
                        .padding()
                    }
                    .onAppear {
                        proxy.scrollTo(lines.count - 1, anchor: .bottom)
                    }
                }
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.logsShowRaw)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await load()
                    }
                } label: {
                    Label(strings.refresh, systemSymbol: .arrowClockwise)
                }
            }
        }
        .task {
            await load()
        }
    }

    private func load() async {
        switch await host.system(.errorLog) {
        case let .success(value):
            let lines = (value.stringValue ?? "").split(separator: "\n", omittingEmptySubsequences: false)
            state = .loaded(lines.suffix(Self.lineCount).map(String.init))
        case let .failure(error):
            state = .failed(error.message)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardRawLogView(host: DashboardPanelsPreviewHost())
    }
}
