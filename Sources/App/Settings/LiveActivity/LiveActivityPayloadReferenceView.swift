#if os(iOS) && !targetEnvironment(macCatalyst)
import Shared
import SwiftUI

@available(iOS 17.2, *)
struct LiveActivityPayloadReferenceView: View {
    var body: some View {
        List {
            AppleLikeListTopRowHeader(
                image: .codeBracesIcon,
                title: L10n.LiveActivity.Reference.title,
                subtitle: L10n.LiveActivity.Reference.subtitle
            )

            ForEach(LiveActivityPayloadFieldGroup.allCases) { group in
                Section(group.title) {
                    ForEach(group.fields) { field in
                        NavigationLink {
                            LiveActivityPayloadFieldView(field: field)
                        } label: {
                            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                                Text(field.name)
                                    .font(.body.monospaced())
                                Text(field.summary)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .listTopContentMargin()
    }
}

#Preview {
    if #available(iOS 17.2, *) {
        NavigationStack {
            LiveActivityPayloadReferenceView()
        }
    }
}
#endif
