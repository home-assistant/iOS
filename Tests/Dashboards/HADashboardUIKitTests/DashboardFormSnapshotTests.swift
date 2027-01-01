#if os(iOS)
import Foundation
@testable import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws a form with a field for each selector a form maps onto the design system, over the
/// preview home, in light and dark. Recorded as the other renderer snapshots are: on an iPhone 17
/// running iOS 27.2.
@Suite(.serialized)
@MainActor
struct DashboardFormSnapshotTests {
    private static let fields = HADashboardFormField.fields([
        ["name": "name", "required": true, "selector": ["text": ["suffix": "id"]]],
        ["name": "notes", "selector": ["text": ["multiline": true]]],
        ["name": "aliases", "selector": ["text": ["multiple": true]]],
        ["name": "level", "selector": ["number": ["min": 0, "max": 100, "unit_of_measurement": "%"]]],
        ["name": "enabled", "selector": ["boolean": [:]]],
        ["name": "mode", "selector": ["select": ["options": ["a", "b", "c", "d", "e", "f"]]]],
        ["name": "days", "selector": ["select": ["options": ["mon", "tue", "wed"], "multiple": true]]],
        ["name": "kind", "selector": ["select": ["mode": "box", "options": [
            ["value": "cloud", "label": "Cloud", "description": "Through the maker's servers."],
            ["value": "local", "label": "Local", "description": "On your network only."],
        ]]]],
        ["name": "at", "selector": ["time": [:]]],
        ["name": "on", "selector": ["date": [:]]],
        ["name": "from", "selector": ["datetime": [:]]],
        ["name": "for", "selector": ["duration": ["enable_day": true]]],
        ["name": "color", "selector": ["color_rgb": [:]]],
        ["name": "white", "selector": ["color_temp": ["unit": "kelvin"]]],
        ["name": "icon", "selector": ["icon": [:]]],
        ["name": "light", "selector": ["entity": ["filter": ["domain": "light"]]]],
        ["name": "area", "selector": ["area": [:]]],
        ["name": "target", "selector": ["target": [:]]],
        ["name": "actions", "selector": ["action": [:]]],
        ["name": "upload", "selector": ["file": ["accept": "*"]]],
    ])

    private static let data: [String: HADashboardValue] = [
        "name": "garden",
        "aliases": ["backyard", "lawn"],
        "level": 40,
        "enabled": true,
        "mode": "c",
        "days": ["tue"],
        "kind": "local",
        "at": "07:30:00",
        "on": "2026-12-21",
        "from": "2026-12-21 18:30:00",
        "for": ["days": 1, "hours": 2, "minutes": 30, "seconds": 0],
        "color": [255, 160, 0],
        "white": 4000,
        "icon": "mdi:flower",
        "target": ["entity_id": ["light.desk"]],
        "light": "light.reading",
        "actions": [["action": "light.turn_on"]],
    ]

    private static let locationFields = HADashboardFormField.fields([
        ["name": "location", "required": true, "selector": ["location": [:]]],
        ["name": "home", "selector": ["location": [:]]],
        ["name": "area", "selector": ["location": ["radius": true, "icon": "mdi:radar"]]],
        ["name": "zone", "selector": ["location": ["radius": true, "radius_readonly": true]]],
    ])

    private static let locationData: [String: HADashboardValue] = [
        "location": ["latitude": 52.3731, "longitude": 4.8922],
        "area": ["latitude": -33.8568, "longitude": 151.2153, "radius": 250],
        "zone": ["latitude": 40.6892, "longitude": -74.0445],
    ]

    @Test func everySelector() async {
        await assertForm(
            DashboardFormView(fields: Self.fields, data: .constant(Self.data), errors: ["name": "already_exists"]),
            named: "every-selector",
            height: 1900
        )
    }

    /// Without their maps, whose tiles come from the network.
    @Test func locations() async {
        await assertForm(
            DashboardFormView(fields: Self.locationFields, data: .constant(Self.locationData)),
            named: "locations",
            height: 1000
        )
    }

    private func assertForm(
        _ form: some View,
        named name: String,
        height: CGFloat,
        testName: String = #function
    ) async {
        let view = ScrollView {
            form
                .padding(DesignSystem.Spaces.two)
        }
        .environment(\.dashboardFormShowsMap, false)
        .environmentObject(DashboardSnapshotFixtures.context)
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.timeZone, TimeZone(identifier: "UTC") ?? .gmt)
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await DashboardSnapshotRenderer.image(
                of: view,
                style: style,
                width: DashboardSnapshotRenderer.phone.width,
                height: height
            )
            assertSnapshot(
                of: image,
                as: .image(precision: 0.99, perceptualPrecision: 0.98, scale: DashboardSnapshotRenderer.scale),
                named: "\(name)-\(style == .light ? "light" : "dark")",
                testName: testName
            )
        }
    }
}
#endif
