import HAVocabulary
import SwiftUI

/// One domain: how the server spells it, and the feature flags its entities can have.
struct DomainDetailView: View {
    let domain: Domain

    var body: some View {
        List {
            Section {
                LabeledContent("Case", value: "\(domain)")
                LabeledContent("Raw value") {
                    Text(domain.rawValue)
                        .font(.body.monospaced())
                }
                LabeledContent("Entity id") {
                    Text("\(domain.rawValue).example")
                        .font(.body.monospaced())
                }
            }
            if let kind = FeatureKind(domain: domain) {
                Section {
                    ForEach(kind.flags) { flag in
                        LabeledContent(flag.name, value: "\(flag.bit)")
                    }
                    NavigationLink("Try a supported_features value") {
                        FeatureFlagsView(kind: kind)
                    }
                } header: {
                    Text("Feature flags")
                }
            } else {
                Section {
                    Text("The package has no feature flags for this domain.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(domain.rawValue)
    }
}

#Preview {
    NavigationStack {
        DomainDetailView(domain: .cover)
    }
}
