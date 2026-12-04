import Foundation
import PromiseKit
@testable import Shared
import XCTest

class NowPlayingSensorTests: LabsSensorTestCase {
    func testWaitsForMediaLibraryAccess() throws {
        Current.systemStatus.isMediaLibraryAuthorized = { false }
        Current.systemStatus.nowPlaying = {
            XCTFail("read without access")
            return NowPlayingItem(playbackState: "playing")
        }

        let nowPlaying = try hang(NowPlayingSensor(request: request).sensors())[0]

        XCTAssertEqual(nowPlaying.UniqueID, "now_playing")
        XCTAssertEqual(nowPlaying.Name, "Now Playing")
        XCTAssertEqual(nowPlaying.State as? String, "unavailable")
    }

    func testNothingIsReadWhileTheSensorIsOff() throws {
        disable(.nowPlaying)
        Current.systemStatus.isMediaLibraryAuthorized = { true }
        Current.systemStatus.nowPlaying = {
            XCTFail("read while off")
            return NowPlayingItem(playbackState: "playing")
        }

        let nowPlaying = try hang(NowPlayingSensor(request: request).sensors())[0]

        XCTAssertEqual(nowPlaying.State as? String, "unavailable")
    }

    func testReportsWhatIsPlaying() throws {
        Current.systemStatus.isMediaLibraryAuthorized = { true }
        Current.systemStatus.nowPlaying = {
            NowPlayingItem(
                playbackState: "playing",
                title: "Aquarela",
                artist: "Toquinho",
                album: "Aquarela",
                duration: 241.6
            )
        }

        let nowPlaying = try hang(NowPlayingSensor(request: request).sensors())[0]

        XCTAssertEqual(nowPlaying.State as? String, "playing")
        XCTAssertEqual(nowPlaying.Icon, "mdi:music")
        XCTAssertEqual(nowPlaying.Attributes?["Title"] as? String, "Aquarela")
        XCTAssertEqual(nowPlaying.Attributes?["Artist"] as? String, "Toquinho")
        XCTAssertEqual(nowPlaying.Attributes?["Album"] as? String, "Aquarela")
        XCTAssertEqual(nowPlaying.Attributes?["Duration"] as? Int, 242)
    }

    func testNothingPlayingLeavesTheAttributesOut() throws {
        Current.systemStatus.isMediaLibraryAuthorized = { true }
        Current.systemStatus.nowPlaying = { NowPlayingItem(playbackState: "stopped") }

        let nowPlaying = try hang(NowPlayingSensor(request: request).sensors())[0]

        XCTAssertEqual(nowPlaying.State as? String, "stopped")
        XCTAssertEqual(nowPlaying.Icon, "mdi:music-off")
        XCTAssertEqual(nowPlaying.Attributes?.isEmpty, true)
    }

    func testPlaybackStatesDescribeThemselves() {
        XCTAssertEqual(SystemStatusWrapper.description(of: .playing), "playing")
        XCTAssertEqual(SystemStatusWrapper.description(of: .paused), "paused")
        XCTAssertEqual(SystemStatusWrapper.description(of: .stopped), "stopped")
        XCTAssertEqual(SystemStatusWrapper.description(of: .interrupted), "interrupted")
        XCTAssertEqual(SystemStatusWrapper.description(of: .seekingForward), "seeking")
        XCTAssertEqual(SystemStatusWrapper.description(of: .seekingBackward), "seeking")
    }

    func testTheRealAccessCanBeRead() {
        _ = SystemStatusWrapper().isMediaLibraryAuthorized()
    }
}
