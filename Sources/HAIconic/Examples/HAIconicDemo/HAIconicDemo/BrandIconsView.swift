import HAIconic
import SwiftUI
import UIKit

/// The logos the frontend draws for `mdi:` names that Material Design Icons does not have, drawn
/// from their SVG paths at the chosen size and colour.
struct BrandIconsView: View {
    @Binding var style: IconStyle

    var body: some View {
        List {
            Section {
                ForEach(BrandIcon.allCases, id: \.self) { brand in
                    HStack(spacing: 16) {
                        Image(uiImage: brand.image(ofSize: style.size, color: style.uiColor))
                            .frame(minWidth: 32)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(brand.rawValue)
                                .font(.body.monospaced())
                            Text(IconSearch.frontendName(of: brand.rawValue))
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            UIPasteboard.general.string = brand.rawValue
                        } label: {
                            Image(uiImage: MaterialDesignIcons.contentCopyIcon.image(
                                ofSize: CGSize(width: 20, height: 20),
                                color: nil
                            ).withRenderingMode(.alwaysTemplate))
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Copy \(brand.rawValue)")
                    }
                }
            } footer: {
                Text("""
                The frontend bundles these logos and serves them under the mdi: prefix. \
                The font has no icon by these names, so MaterialDesignIcons(named:) falls back for them.
                """)
            }
        }
        .navigationTitle("Brand icons")
        .toolbar {
            IconStyleButton(style: $style)
        }
    }
}

#Preview {
    MaterialDesignIcons.register()
    return NavigationStack {
        BrandIconsView(style: .constant(IconStyle()))
    }
}
