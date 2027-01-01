import HADashboardUIKit
import SwiftUI

/// The entity ID format page (`ha-config-section-entity-id-format` with its
/// `ha-config-entity-id-format`), under the system's bar: the parts a new entity's id is made of,
/// in order, each removable and others added, what the format makes of two example entities as
/// the server would write them, the way back to the default, and the bar's button that saves.
public struct DashboardEntityIdFormatPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[EntityIdPart]>.loading
    @State private var format: [EntityIdPart] = []
    /// The examples' ids as the server writes them, by the example's name; `nil` in it for one
    /// the server could not write.
    @State private var previews: [String: String?] = [:]
    @State private var isSaving = false
    @State private var failure: String?

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(saved):
                list(saved)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.entityIdFormatTitle)
        .navigationBarTitleDisplayMode(.large)
        .systemPagesFailureAlert($failure)
        .task {
            await load()
        }
        .task(id: format) {
            await preview()
        }
    }

    private func name(_ part: EntityIdPart) -> String {
        strings.entityIdParts[part.rawValue] ?? part.rawValue
    }

    private func list(_ saved: [EntityIdPart]) -> some View {
        HAInsetList {
            Section {
                ForEach(format, id: \.self) { part in
                    Text(name(part))
                }
                .onMove { format.move(fromOffsets: $0, toOffset: $1) }
                .onDelete { format.remove(atOffsets: $0) }
                let unused = EntityIdPart.known.filter { !format.contains($0) }
                if !unused.isEmpty {
                    Menu {
                        ForEach(unused, id: \.self) { part in
                            Button(name(part)) {
                                format.append(part)
                            }
                        }
                    } label: {
                        Label(strings.entityIdFormatAdd, systemSymbol: .plus)
                    }
                }
                Button(strings.entityIdFormatReset) {
                    format = EntityIdPart.defaultFormat
                }
                .disabled(format == EntityIdPart.defaultFormat)
            } header: {
                Text(strings.entityIdFormatLabel)
            } footer: {
                Text(strings.entityIdFormatDescription)
            }
            Section(strings.entityIdFormatExamples) {
                ForEach(strings.entityIdExamples, id: \.name) { example in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(example.name)
                            .haFont(.headline)
                        switch previews[example.name] {
                        case let .some(.some(entityId)):
                            Text(entityId)
                                .haFont(.subheadline.monospaced())
                        case .some(.none):
                            Text(strings.entityIdFormatPreviewError)
                                .haFont(.subheadline)
                                .foregroundStyle(Color.haErrorColor)
                        case nil:
                            ProgressView()
                        }
                        ForEach(example.listedParts, id: \.self) { part in
                            let value = "\(name(part)): \(example.parts[part] ?? "")"
                            let isUsed = format.contains(part)
                            Text(isUsed ? value : strings.entityIdFormatUnusedPart(value))
                                .haFont(.footnote)
                                .haTextStyle(isUsed ? .secondary : .tertiary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .environment(\.editMode, .constant(.active))
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(strings.save) {
                    Task {
                        await save()
                    }
                }
                // A part a newer server has is not known by its name here, and cannot be sent back.
                .disabled(isSaving || format == saved || format.isEmpty || format.contains(.unknown))
            }
        }
    }

    private func load() async {
        switch await host.systemPages(.entityRegistrySettings) {
        case let .success(value):
            let saved = EntityIdPart.format(in: value)
            format = saved
            state = .loaded(saved)
        case let .failure(error):
            state = .failed(error.message)
        }
    }

    /// The examples' ids, written by the server as it would write an entity's (`slugify`).
    private func preview() async {
        for example in strings.entityIdExamples {
            let name = example.fullName(format: format)
            let answer = await host.systemPages(.slugify(name))
            guard !Task.isCancelled else {
                return
            }
            switch answer {
            case let .success(value):
                let slug = value["slug"]?.stringValue ?? value.stringValue
                previews[example.name] = slug.map { "\(EntityIdExample.domain).\($0)" }
            case .failure:
                previews[example.name] = .some(nil)
            }
        }
    }

    /// Saves the format; the default one is saved as none, as the frontend does.
    private func save() async {
        isSaving = true
        defer { isSaving = false }
        let parts = format == EntityIdPart.defaultFormat ? nil : format
        switch await host.systemPages(.updateEntityIdFormat(parts)) {
        case .success:
            state = .loaded(format)
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardEntityIdFormatPage(host: DashboardSystemPagesPreviewHost())
    }
}
