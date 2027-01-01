import HADashboardUIKit
import SwiftUI

/// The certificate remote access is served with (`dialog-cloud-certificate`), in a sheet: when it
/// expires, its fingerprint and the names it stands for.
struct DashboardCloudCertificateView: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    let certificate: CloudCertificate

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(expiration)
                    Text(verbatim: "(\(cloud.certificateAutoRenewed))")
                }
                Text(verbatim: "\(cloud.certificateFingerprint) \(certificate.fingerprint)")
                    .textSelection(.enabled)
                Text(cloud.certificateAlternativeNames)
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    ForEach(certificate.alternativeNames, id: \.self) { name in
                        HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
                            Text(verbatim: "•")
                            Text(name)
                                .font(.system(size: 14, design: .monospaced))
                                .textSelection(.enabled)
                        }
                    }
                }
            }
            .font(DesignSystem.Font.body)
            .fixedSize(horizontal: false, vertical: true)
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(cloud.certificateInformation)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }

    private var expiration: String {
        let date = certificate.expireDate.map(context.presenter.dateTimeWithSecondsText) ?? ""
        return "\(strings.cloud.certificateExpirationDate) \(date)"
    }
}

#Preview {
    NavigationStack {
        DashboardCloudCertificateView(certificate: CloudCertificate(
            commonName: "abcdef.ui.nabu.casa",
            expireDate: Date(timeIntervalSince1970: 1_803_902_400),
            fingerprint: "A1:B2:C3:D4:E5:F6:07:18:29:3A:4B:5C:6D:7E:8F:90:A1:B2:C3:D4",
            alternativeNames: ["abcdef.ui.nabu.casa", "home.example.com"]
        ))
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
