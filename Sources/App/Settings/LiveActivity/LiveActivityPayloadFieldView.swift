#if os(iOS) && !targetEnvironment(macCatalyst)
import Shared
import SwiftUI

@available(iOS 17.2, *)
struct LiveActivityPayloadFieldView: View {
    let field: LiveActivityPayloadField

    @State private var didCopy = false

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(field.name)
                        .font(.title.monospaced().weight(.bold))
                    Text(field.summary)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(L10n.LiveActivity.Reference.declaration)
                        .font(.title2.weight(.bold))
                    ScrollView(.horizontal, showsIndicators: false) {
                        Text(YAMLSyntaxHighlighter.highlight(field.declaration))
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                            .fixedSize(horizontal: true, vertical: false)
                            .padding(DesignSystem.Spaces.two)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        Color(uiColor: .secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one)
                    )
                }

                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(L10n.LiveActivity.Reference.discussion)
                        .font(.title2.weight(.bold))
                    Text(field.discussion)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(L10n.LiveActivity.Reference.example)
                        .font(.title2.weight(.bold))
                    ScrollView(.horizontal, showsIndicators: false) {
                        Text(YAMLSyntaxHighlighter.highlight(field.example))
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                            .fixedSize(horizontal: true, vertical: false)
                            .padding(DesignSystem.Spaces.two)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        Color(uiColor: .secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one)
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DesignSystem.Spaces.two)
        }
        .navigationTitle(field.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    UIPasteboard.general.string = field.example
                    withAnimation { didCopy = true }
                } label: {
                    Label(
                        didCopy ? L10n.LiveActivity.Samples.copied : L10n.LiveActivity.Samples.copy,
                        systemSymbol: didCopy ? .checkmark : .docOnDoc
                    )
                }
            }
        }
    }
}

#Preview {
    if #available(iOS 17.2, *) {
        NavigationStack {
            LiveActivityPayloadFieldView(field: .when)
        }
    }
}
#endif
