import SwiftUI

/// One of the numbered steps beside the QR code.
struct TVPairingStepView: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 24) {
            Text(number, format: .number)
                .font(.system(size: 29, weight: .bold))
                .frame(width: 56, height: 56)
                .background(.white.opacity(0.15), in: Circle())
            Text(text)
                .font(.system(size: 33))
                .foregroundStyle(.white.opacity(0.85))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TVPairingStepView(number: 1, text: "Do something")
}
