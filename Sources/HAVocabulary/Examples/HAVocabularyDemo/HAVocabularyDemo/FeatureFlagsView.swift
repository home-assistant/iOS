import SwiftUI

/// Reads a `supported_features` number the way the package does: pick a kind of entity, type the
/// number or switch bits on and off, and see which features it has.
struct FeatureFlagsView: View {
    @State var kind: FeatureKind
    @State private var features = 0

    var body: some View {
        List {
            Section {
                Picker("Kind", selection: $kind) {
                    ForEach(FeatureKind.allCases) { kind in
                        Text(kind.rawValue).tag(kind)
                    }
                }
                LabeledContent("supported_features") {
                    TextField("0", value: $features, format: .number)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.numberPad)
                        .font(.body.monospaced())
                }
            } footer: {
                Text(
                    "\(kind.flags.filter { $0.isSupported(features) }.count) of \(kind.flags.count) features supported"
                )
            }
            Section {
                ForEach(kind.flags) { flag in
                    Toggle(isOn: Binding(
                        get: { flag.isSupported(features) },
                        set: { isOn in
                            features = isOn ? features | flag.bit : features & ~flag.bit
                        }
                    )) {
                        LabeledContent(flag.name, value: "\(flag.bit)")
                    }
                }
            } header: {
                Text("Flags")
            }
        }
        .navigationTitle("Feature flags")
    }
}

#Preview {
    NavigationStack {
        FeatureFlagsView(kind: .cover)
    }
}
