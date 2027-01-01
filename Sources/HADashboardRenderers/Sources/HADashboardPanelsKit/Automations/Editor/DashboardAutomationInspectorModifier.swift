import SwiftUI

/// Shows the editor of the block in focus in the system's inspector: a column beside the automation
/// where there is room for one, a sheet over it where there is not. Before iOS 17 there is no
/// inspector, and the rows push the editor instead.
///
/// The sheet is one of its own, not the one the system makes of an inspector: that one is part of
/// the page's navigation, whose bar would take the editor's title and buttons.
struct DashboardAutomationInspectorModifier<Editor: View>: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Binding var focus: DashboardAutomationFocus
    @ViewBuilder let editor: (DashboardAutomationFocus.Block) -> Editor

    private var hasColumn: Bool {
        horizontalSizeClass == .regular
    }

    func body(content: Content) -> some View {
        if #available(iOS 17, *) {
            content
                .inspector(isPresented: isShown(inColumn: true)) {
                    DashboardAutomationColumnView {
                        blockEditor
                    }
                    .id(focus.block?.id)
                    .inspectorColumnWidth(min: 320, ideal: 400, max: 520)
                }
                .sheet(isPresented: isShown(inColumn: false)) {
                    // A block with blocks inside pushes their editors here.
                    NavigationStack {
                        blockEditor
                    }
                    .haSoftTopEdge()
                    .id(focus.block?.id)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationContentInteraction(.scrolls)
                    .haSystemSpinners()
                }
        } else {
            content
        }
    }

    @ViewBuilder
    private var blockEditor: some View {
        if let block = focus.block {
            editor(block)
        }
    }

    /// Whether the block is shown in one of the two forms; only the one in use closes it.
    private func isShown(inColumn: Bool) -> Binding<Bool> {
        Binding(
            get: { focus.isShown && hasColumn == inColumn },
            set: { isShown in
                if !isShown, hasColumn == inColumn {
                    focus.close()
                }
            }
        )
    }

    /// Whether the system has an inspector to show a block in.
    static var isAvailable: Bool {
        if #available(iOS 17, *) {
            true
        } else {
            false
        }
    }
}

#Preview {
    Text(verbatim: "Automation")
        .modifier(DashboardAutomationInspectorModifier(focus: .constant({
            var focus = DashboardAutomationFocus()
            focus.open(0, in: "triggers")
            return focus
        }())) { block in
            Text(verbatim: "\(block.list) \(block.index)")
        })
}
