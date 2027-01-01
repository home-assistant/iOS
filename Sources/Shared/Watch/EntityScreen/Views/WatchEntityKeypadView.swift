import SwiftUI

/// The keys an alarm's code is typed on, and how much of it has been typed.
public struct WatchEntityKeypadView: View {
    let entry: WatchEntityCodeEntry
    let onKey: (WatchEntityCodeEntry.Key) -> Void

    public init(entry: WatchEntityCodeEntry, onKey: @escaping (WatchEntityCodeEntry.Key) -> Void) {
        self.entry = entry
        self.onKey = onKey
    }

    public var body: some View {
        VStack(spacing: 5) {
            Text(verbatim: String(repeating: "●", count: entry.code.count))
                .font(.system(size: 12))
                .frame(height: 16)
                .accessibilityLabel(Text(verbatim: FrontendStrings.uiCardAlarmControlPanelCode))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 3), spacing: 5) {
                ForEach(WatchEntityCodeEntry.keys, id: \.self) { key in
                    WatchEntityKeypadKey(key: key, isEnabled: key != .submit || !entry.code.isEmpty, onKey: onKey)
                }
            }
        }
        .padding(.horizontal, 6)
    }
}

#Preview {
    WatchEntityKeypadView(entry: .init(), onKey: { _ in })
        .frame(width: 208, height: 248)
        .background(.black)
}
