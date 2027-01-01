import SwiftUI

/// Grouping media players from one's details (`dialog-join-media-players`) in a sheet: the player
/// itself, which is always part of its group, then the other players of its integration that can
/// join, each with a switch; "Select all" turns them all on, and "Apply" makes the group what is
/// chosen.
public struct DashboardMediaPlayerJoinSheet: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @State private var selected: [String] = []
    @State private var members: [String] = []
    @State private var hasStarted = false
    private let entityId: String
    private let strings: MediaPlayerJoinStrings

    public init(entityId: String, strings: MediaPlayerJoinStrings = MediaPlayerJoinStrings()) {
        self.entityId = entityId
        self.strings = strings
    }

    public var body: some View {
        let candidates = MediaPlayerJoin.candidates(for: entityId, hass: context.hass)
        NavigationStack {
            ScrollView {
                VStack(spacing: .zero) {
                    HAListItemSwitch(headline: name(of: entityId), isOn: .constant(true))
                        .disabled(true)
                    ForEach(candidates, id: \.self) { candidate in
                        HAListItemSwitch(
                            headline: name(of: candidate),
                            isOn: Binding(
                                get: { selected.contains(candidate) },
                                set: { isOn in
                                    selected.removeAll { $0 == candidate }
                                    if isOn {
                                        selected.append(candidate)
                                    }
                                }
                            )
                        )
                    }
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
            }
            .navigationTitle(strings.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(strings.selectAll) {
                        selected = candidates
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.apply) {
                        for call in MediaPlayerJoin.calls(entityId: entityId, selected: selected, members: members) {
                            context.perform(.performAction(call))
                        }
                        dismiss()
                    }
                }
            }
        }
        .haSoftTopEdge()
        .onAppear {
            guard !hasStarted else {
                return
            }
            hasStarted = true
            members = MediaPlayerJoin.members(of: entityId, hass: context.hass)
            selected = members
        }
    }

    private func name(of entityId: String) -> String {
        context.hass.states[entityId]?.attributes["friendly_name"]?.stringValue ?? entityId
    }
}
