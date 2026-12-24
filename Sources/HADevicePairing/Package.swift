// swift-tools-version:5.9
import PackageDescription

/// Signing an Apple TV in with an iPhone: what the TV writes in its QR code, and how the phone hands
/// the sign-in over.
///
/// The TV listens on the local network and shows a QR code with its address and a public key made for
/// that code alone. The phone signs in to Home Assistant on the TV's behalf, encrypts the
/// authorization code with that key and sends it straight to the TV, which exchanges it for tokens of
/// its own. No token goes through the phone, and nothing goes through a server in between.
///
/// Both apps link it, so there is one implementation of each side. Apple frameworks only.
let package = Package(
    name: "HADevicePairing",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .tvOS(.v17),
    ],
    products: [
        .library(name: "HADevicePairing", targets: ["HADevicePairing"]),
    ],
    targets: [
        .target(name: "HADevicePairing", path: "Sources"),
        .testTarget(name: "HADevicePairingTests", dependencies: ["HADevicePairing"], path: "Tests"),
    ]
)
