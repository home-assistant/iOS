@testable import HomeAssistant
import Testing

struct ZoneManagerIgnoreReasonTests {
    @Test(arguments: [
        (ZoneManagerIgnoreReason.duringOneShot, "ignoring during one shot"),
        (.locationMissingEntries, "location update missing evennts"),
        (.locationUpdateTooOld, "location update from the past"),
        (.unknownRegionState, "unknown region state"),
        (.unknownRegion, "unknown region id"),
        (.zoneDisabled, "zone has tracking disabled"),
        (.ignoredSSID("HomeWiFi"), "ignored due to ssid HomeWiFi"),
        (.beaconExitIgnored, "beacon exit ignored"),
        (.passiveBeaconIgnored, "beacon of a passive zone ignored"),
        (.recentlyUpdated, "recent location update already occurred"),
        (.zoneAlreadyExited, "zone already exited through another of its regions"),
    ])
    func errorDescriptionExplainsTheReason(reason: ZoneManagerIgnoreReason, expected: String) {
        #expect(reason.errorDescription == expected)
        #expect(reason.localizedDescription == expected)
    }
}
