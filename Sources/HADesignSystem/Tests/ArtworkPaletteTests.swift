@testable import HADesignSystem
import SwiftUI
import XCTest

/// The colours a media player's card takes from its artwork: the frontend's `extractColors`,
/// which is `node-vibrant`'s median cut followed by a choice by contrast.
final class ArtworkPaletteTests: XCTestCase {
    /// RGBA bytes of a picture made of runs of one colour each.
    private func pixels(_ runs: [(red: UInt8, green: UInt8, blue: UInt8, count: Int)]) -> [UInt8] {
        runs.flatMap { run in
            (0 ..< run.count).flatMap { _ in [run.red, run.green, run.blue, 255] }
        }
    }

    func testAPictureOfOneColourIsThatColour() throws {
        let swatches = ArtworkColorQuantizer.swatches(pixels: pixels([(200, 40, 40, 100)]), colorCount: 16)
        XCTAssertEqual(swatches.count, 1)
        // Colours are read at five bits a channel, and a box's colour is its middle.
        XCTAssertEqual(swatches.first, ArtworkSwatch(red: 204, green: 44, blue: 44, population: 100))
    }

    func testTransparentPixelsAreNotCounted() {
        XCTAssertTrue(ArtworkColorQuantizer.swatches(pixels: [10, 20, 30, 0, 40, 50, 60, 0], colorCount: 16).isEmpty)
        XCTAssertNil(ArtworkPalette(pixels: [10, 20, 30, 0]))
    }

    func testTheCountOfColoursIsBounded() {
        let picture = pixels([(200, 40, 40, 10)])
        XCTAssertTrue(ArtworkColorQuantizer.swatches(pixels: picture, colorCount: 1).isEmpty)
        XCTAssertTrue(ArtworkColorQuantizer.swatches(pixels: picture, colorCount: 257).isEmpty)
    }

    func testEveryPixelEndsUpInOneOfTheColours() {
        let picture = pixels([(250, 250, 250, 300), (10, 10, 10, 200), (200, 30, 30, 100), (30, 30, 200, 50)])
        let swatches = ArtworkColorQuantizer.swatches(pixels: picture, colorCount: 16)
        XCTAssertEqual(swatches.map(\.population).reduce(0, +), 650)
        XCTAssertLessThanOrEqual(swatches.count, 16)
        XCTAssertGreaterThanOrEqual(swatches.count, 4)
    }

    func testTheMostCommonColourIsTheBackground() throws {
        let picture = pixels([(250, 250, 250, 300), (10, 10, 10, 200), (200, 30, 30, 100)])
        let chosen = try XCTUnwrap(ArtworkPalette.choose(
            from: ArtworkColorQuantizer.swatches(pixels: picture, colorCount: 16)
        ))
        XCTAssertEqual(chosen.background.population, 300)
        XCTAssertGreaterThan(chosen.background.red, 240)
        // The next most common colour that reads on it is the foreground: the near black.
        XCTAssertLessThan(chosen.foreground.red, 30)
    }

    func testAColourThatDoesNotContrastIsPassedOver() throws {
        let background = ArtworkSwatch(red: 250, green: 250, blue: 250, population: 300)
        let pale = ArtworkSwatch(red: 230, green: 230, blue: 230, population: 200)
        let dark = ArtworkSwatch(red: 20, green: 20, blue: 20, population: 100)
        let chosen = try XCTUnwrap(ArtworkPalette.choose(from: [dark, pale, background]))
        XCTAssertEqual(chosen.background, background)
        XCTAssertEqual(chosen.foreground, dark)
    }

    func testASimilarColourWithEnoughContrastStandsInForOneWithout() throws {
        let background = ArtworkSwatch(red: 20, green: 20, blue: 20, population: 300)
        // Too close to the background to read, but the colour the picture has most of after it.
        let muted = ArtworkSwatch(red: 90, green: 80, blue: 80, population: 200)
        // Neither readable nor like the muted colour.
        let blue = ArtworkSwatch(red: 0, green: 0, blue: 60, population: 150)
        // Like the muted colour, and readable: it is taken in its place, ahead of anything else.
        let lighter = ArtworkSwatch(red: 140, green: 130, blue: 130, population: 50)
        XCTAssertLessThan(background.contrastRatio(with: muted), 4.5)
        XCTAssertGreaterThan(background.contrastRatio(with: lighter), 4.5)
        let chosen = try XCTUnwrap(ArtworkPalette.choose(from: [lighter, blue, muted, background]))
        XCTAssertEqual(chosen.background, background)
        XCTAssertEqual(chosen.foreground, lighter)
    }

    func testAColourTooDifferentIsNotAStandIn() throws {
        let background = ArtworkSwatch(red: 120, green: 120, blue: 120, population: 300)
        let muted = ArtworkSwatch(red: 170, green: 150, blue: 150, population: 200)
        let black = ArtworkSwatch(red: 0, green: 0, blue: 0, population: 150)
        // Black is nothing like the muted colour, so it is only reached in its own turn.
        let chosen = try XCTUnwrap(ArtworkPalette.choose(from: [black, muted, background]))
        XCTAssertEqual(chosen.foreground, black)
    }

    func testWithNothingReadableTheTextIsWhiteOrBlack() throws {
        let dark = ArtworkSwatch(red: 20, green: 20, blue: 20, population: 10)
        XCTAssertEqual(try XCTUnwrap(ArtworkPalette.choose(from: [dark])).foreground.red, 255)
        let light = ArtworkSwatch(red: 240, green: 240, blue: 240, population: 10)
        XCTAssertEqual(try XCTUnwrap(ArtworkPalette.choose(from: [light])).foreground.red, 0)
        XCTAssertNil(ArtworkPalette.choose(from: []))
    }

    func testContrastIsWCAGsRoundedToTwoDecimals() {
        let white = ArtworkSwatch(red: 255, green: 255, blue: 255, population: 0)
        let black = ArtworkSwatch(red: 0, green: 0, blue: 0, population: 0)
        XCTAssertEqual(white.contrastRatio(with: black), 21)
        XCTAssertEqual(black.contrastRatio(with: white), 21)
        XCTAssertEqual(white.contrastRatio(with: white), 1)
        // #767676 on white is the well-known 4.54.
        XCTAssertEqual(white.contrastRatio(with: ArtworkSwatch(red: 118, green: 118, blue: 118, population: 0)), 4.54)
    }

    func testBrightnessIsYIQ() {
        XCTAssertEqual(ArtworkSwatch(red: 255, green: 255, blue: 255, population: 0).yiq, 255)
        XCTAssertEqual(ArtworkSwatch(red: 0, green: 0, blue: 0, population: 0).yiq, 0)
        XCTAssertEqual(ArtworkSwatch(red: 255, green: 0, blue: 0, population: 0).yiq, 76.245)
    }
}
