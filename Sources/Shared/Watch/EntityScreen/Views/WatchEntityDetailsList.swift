import HAKit
import SwiftUI

/// What the frontend shows under "Details": when the entity changed, and its attributes.
public struct WatchEntityDetailsList: View {
    let details: WatchEntityDetails
    let now: Date

    public init(details: WatchEntityDetails, now: Date = Current.date()) {
        self.details = details
        self.now = now
    }

    public var body: some View {
        List {
            Section {
                row(L10n.Watch.EntityDetails.lastChanged, relative(details.lastChanged))
                row(L10n.Watch.EntityDetails.lastUpdated, relative(details.lastUpdated))
            } header: {
                Text(verbatim: details.name)
            }
            if !details.attributes.isEmpty {
                Section {
                    ForEach(details.attributes) { attribute in
                        VStack(alignment: .leading, spacing: 0) {
                            Text(verbatim: attribute.name).font(.caption2).foregroundStyle(.secondary)
                            Text(verbatim: attribute.value).font(.caption)
                        }
                    }
                } header: {
                    Text(verbatim: L10n.Watch.EntityDetails.attributes)
                } footer: {
                    Text(verbatim: details.entityId)
                }
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(verbatim: title)
            Spacer()
            Text(verbatim: value).foregroundStyle(.secondary)
        }
        .font(.caption)
    }

    private func relative(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: min(date, now.addingTimeInterval(-1)), relativeTo: now)
    }
}

#Preview {
    let entity = try? HAEntity(
        entityId: "sensor.temperature",
        state: "21.4",
        lastChanged: Date(timeIntervalSinceNow: -600),
        lastUpdated: Date(timeIntervalSinceNow: -60),
        attributes: ["friendly_name": "Temperature", "state_class": "measurement"],
        context: .init(id: "", userId: "", parentId: "")
    )
    return List {
        if let entity {
            WatchEntityDetailsList(details: .init(entity: entity))
        }
    }
}
