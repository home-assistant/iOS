import HAVocabulary
import SwiftUI

/// The demo's first screen: one row per part of the vocabulary.
struct VocabularyHomeView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        DomainListView()
                    } label: {
                        LabeledContent("Domains", value: "\(Domain.allCases.count)")
                    }
                    NavigationLink {
                        RawValueListView(
                            title: "Actions",
                            rows: Service.allCases.map { RawValueRow(name: "\($0)", rawValue: $0.rawValue) }
                        )
                    } label: {
                        LabeledContent("Actions", value: "\(Service.allCases.count)")
                    }
                    NavigationLink {
                        RawValueListView(
                            title: "Device classes",
                            rows: DeviceClass.allCases.map { RawValueRow(name: "\($0)", rawValue: $0.rawValue) }
                        )
                    } label: {
                        LabeledContent("Device classes", value: "\(DeviceClass.allCases.count)")
                    }
                    NavigationLink {
                        RawValueListView(
                            title: "States",
                            rows: Domain.State.allCases.map { RawValueRow(name: "\($0)", rawValue: $0.rawValue) }
                        )
                    } label: {
                        LabeledContent("States", value: "\(Domain.State.allCases.count)")
                    }
                } header: {
                    Text("Names")
                }
                Section {
                    NavigationLink("Feature flags") {
                        FeatureFlagsView(kind: .light)
                    }
                    NavigationLink("A thermostat") {
                        ClimateStateView()
                    }
                } header: {
                    Text("Reading an entity")
                } footer: {
                    Text("Everything here comes from HAVocabulary and built-in fixtures. No server is needed.")
                }
            }
            .navigationTitle("HAVocabulary")
        }
    }
}

#Preview {
    VocabularyHomeView()
}
