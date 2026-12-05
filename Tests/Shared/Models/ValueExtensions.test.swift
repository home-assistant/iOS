import CoreLocation
import Foundation
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// Small parsing and formatting helpers on Foundation, UIKit and SwiftUI types.
struct ValueExtensionsTests {
    @Test func degreesParseFromTemplateValues() {
        #expect(CLLocationDegrees(templateValue: "12.5") == 12.5)
        #expect(CLLocationDegrees(templateValue: 12.5) == 12.5)
        #expect(CLLocationDegrees(templateValue: 12) == 12)
        #expect(CLLocationDegrees(templateValue: nil) == nil)
        #expect(CLLocationDegrees(templateValue: ["not": "a number"]) == nil)
    }

    @Test func djb2HashIsStableAndDistinguishesStrings() {
        #expect("".djb2hash == 5381)
        #expect("a".djb2hash == 5381 * 33 + 97)
        #expect("ab".djb2hash != "ba".djb2hash)
    }

    @Test func placeholdersAreSubstituted() {
        #expect("Turn {name} to {value}".applying(placeholders: ["name": "Lamp", "value": "on"]) == "Turn Lamp to on")
        #expect("No placeholders".applying(placeholders: ["name": "Lamp"]) == "No placeholders")
    }

    @Test func capitalizingAnEmptyStringLeavesItEmpty() {
        #expect("".capitalizedFirst == "")
        #expect("".nilIfEmptyUnlessTranslationKey == nil)
    }

    @Test func missingAttributesAreAddedWithoutReplacingExistingOnes() {
        let text = NSMutableAttributedString(string: "ab")
        text.addAttribute(.foregroundColor, value: UIColor.red, range: NSRange(location: 0, length: 1))
        text.addMissingAttributes([.foregroundColor: UIColor.blue])

        #expect(text.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor == .red)
        #expect(text.attribute(.foregroundColor, at: 1, effectiveRange: nil) as? UIColor == .blue)
    }

    @Test func cssNamesAndShortHexResolveToColors() {
        #expect(Self.rgba(Color(uiColor: UIColor(hex: "red"))) == [255, 0, 0, 255])
        #expect(Self.rgba(Color(uiColor: UIColor(hex: "#f00"))) == [255, 0, 0, 255])
    }

    /// The optional-taking initializer is Shared's own (the design system's takes a plain string): it
    /// falls back to the primary color for anything that isn't six or eight hex digits.
    @Test func optionalHexFallsBackToThePrimaryColor() {
        let primary = Self.rgba(Color(uiColor: UIColor(Color.haPrimary)))
        let notHex: String? = "#xyz123"
        let shortHex: String? = "#abc"
        let valid: String? = "#00ff00"
        #expect(Self.rgba(Color(hex: notHex)) == primary)
        #expect(Self.rgba(Color(hex: shortHex)) == primary)
        #expect(Self.rgba(Color(hex: valid)) == [0, 255, 0, 255])
    }

    /// A color without RGB components (a pattern) has no hex form.
    @Test func aPatternColorHasNoHex() {
        let pattern = UIColor(patternImage: UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in })
        #expect(Color(uiColor: pattern).hex() == nil)
    }

    private static func rgba(_ color: Color) -> [CGFloat] {
        let resolved = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue, alpha].map { ($0 * 255).rounded() }
    }
}
