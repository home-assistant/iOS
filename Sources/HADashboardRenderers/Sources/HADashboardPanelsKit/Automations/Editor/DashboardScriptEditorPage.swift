import HADashboardUIKit
import SwiftUI

/// The script editor of Home Assistant's settings (`ha-script-editor`):
/// `/config/script/edit/<object id>`, `/config/script/edit/new` and, read-only,
/// `/config/script/show/<entity_id>`.
public struct DashboardScriptEditorPage<Host: DashboardAutomationsHost>: View {
    @ObservedObject private var host: Host
    private let source: DashboardEditorSource
    private let isPushed: Bool

    /// - Parameters:
    ///   - isExpanded: the frontend's `?expanded=1`, which unfolds every row; the rows here open on
    ///     a screen of their own, so there is nothing to unfold.
    ///   - isPushed: whether it is pushed on a stack. At the root of a sheet it is not, and is given
    ///     a close button.
    public init(host: Host, source: DashboardEditorSource, isExpanded: Bool = false, isPushed: Bool = true) {
        self.host = host
        self.source = source
        self.isPushed = isPushed
    }

    public var body: some View {
        DashboardConfigEditorView(host: host, kind: .script, source: source, isPushed: isPushed)
    }
}

#Preview {
    NavigationStack {
        DashboardScriptEditorPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            source: .stored(id: "goodnight")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
