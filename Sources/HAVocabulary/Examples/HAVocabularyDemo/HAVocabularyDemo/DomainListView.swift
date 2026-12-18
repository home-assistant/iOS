import HAVocabulary
import SwiftUI

/// Reads the domain of an entity id typed in, and lists every domain the package knows.
struct DomainListView: View {
    @State private var entityId = "binary_sensor.front_door"
    @State private var search = ""

    private var matchingDomains: [Domain] {
        Domain.allCases.filter { search.isEmpty || $0.rawValue.contains(search.lowercased()) }
    }

    var body: some View {
        List {
            Section {
                TextField("Entity id", text: $entityId)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(.body.monospaced())
                if let domain = Domain(entityId: entityId) {
                    NavigationLink(value: domain) {
                        LabeledContent("Domain", value: "\(domain)")
                    }
                } else {
                    LabeledContent("Domain", value: "None")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Read an entity id")
            }
            Section {
                ForEach(matchingDomains, id: \.self) { domain in
                    NavigationLink(value: domain) {
                        LabeledContent(String(describing: domain)) {
                            Text(domain.rawValue)
                                .font(.callout.monospaced())
                        }
                    }
                }
            } header: {
                Text("Every domain")
            }
        }
        .searchable(text: $search)
        .navigationTitle("Domains")
        .navigationDestination(for: Domain.self) { domain in
            DomainDetailView(domain: domain)
        }
    }
}

#Preview {
    NavigationStack {
        DomainListView()
    }
}
