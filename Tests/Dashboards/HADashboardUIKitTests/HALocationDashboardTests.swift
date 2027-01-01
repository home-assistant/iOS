#if os(iOS)
@testable import HADashboardUIKit
import Testing

/// What a location selector's value is on the design system's field, and back.
struct HALocationDashboardTests {
    private let home = HALocation(latitude: 52.3731, longitude: 4.8922, radius: 100)
    private let plain = HADashboardLocationSelector()
    private let wide = HADashboardLocationSelector(hasRadius: true)

    @Test func aFieldWithoutAPlaceShowsWhereHomeAssistantIs() {
        #expect(
            HALocation(value: nil, selector: plain, home: home)
                == HALocation(latitude: 52.3731, longitude: 4.8922)
        )
        // As wide as the frontend starts one, and not as the home zone is.
        #expect(
            HALocation(value: nil, selector: wide, home: home)
                == HALocation(latitude: 52.3731, longitude: 4.8922, radius: 1000)
        )
        #expect(HALocation(value: .null, selector: plain, home: nil) == HALocation(latitude: nil, longitude: nil))
    }

    @Test func aPlaceIsReadAsItIsWritten() {
        let value: HADashboardValue = ["latitude": -33.8568, "longitude": 151, "radius": 250]
        #expect(
            HALocation(value: value, selector: wide, home: home)
                == HALocation(latitude: -33.8568, longitude: 151, radius: 250)
        )
        #expect(HALocation(value: value, selector: plain, home: home).radius == nil)
        #expect(
            HALocation(value: ["latitude": 1], selector: plain, home: home)
                == HALocation(latitude: 1, longitude: nil)
        )
    }

    @Test func aPlaceIsWrittenAsTheServerTakesIt() {
        let place = HALocation(latitude: 1.5, longitude: -2, radius: 30)
        #expect(place.value(changing: nil) == ["latitude": 1.5, "longitude": -2, "radius": 30])
        // An empty number is not there, and what the field does not know stays.
        #expect(
            HALocation(latitude: nil, longitude: 4).value(changing: ["latitude": 1, "longitude": 2, "name": "x"])
                == ["longitude": 4, "name": "x"]
        )
    }
}
#endif
