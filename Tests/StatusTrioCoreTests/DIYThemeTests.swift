import SwiftUI
import XCTest
@testable import StatusTrioCore

/// Guards the DIY design tokens: the ladder has to stay ordered, the palette has
/// to stay readable in both appearances, and the panel geometry has to keep
/// fitting inside the fixed panel width. A restyle may change values here, but it
/// has to keep these relationships.
final class DIYThemeTests: XCTestCase {
    func testSpacingLadderIsMonotonic() {
        let ladder = [
            DIYMetrics.xxs, DIYMetrics.xs, DIYMetrics.s,
            DIYMetrics.m, DIYMetrics.l, DIYMetrics.xl, DIYMetrics.page
        ]
        for (a, b) in zip(ladder, ladder.dropFirst()) {
            XCTAssertLessThan(a, b, "spacing tokens must increase along the ladder")
        }
        XCTAssertEqual(DIYMetrics.xxs.truncatingRemainder(dividingBy: 2), 0)
        XCTAssertEqual(DIYMetrics.xxs, 4, "the grid is a 2 pt ladder anchored at 4")
    }

    func testRadiusLadderIsOrdered() {
        XCTAssertLessThan(DIYRadius.chip, DIYRadius.control)
        XCTAssertLessThan(DIYRadius.control, DIYRadius.row)
        XCTAssertLessThan(DIYRadius.row, DIYRadius.card)
        XCTAssertLessThanOrEqual(DIYRadius.card, DIYRadius.panel)
        XCTAssertGreaterThan(DIYRadius.pill, 100, "a pill radius is effectively a capsule")
    }

    func testPanelGeometryFitsTheFixedWidth() {
        XCTAssertEqual(DIYMetrics.panelWidth, 330, "window placement maths reads this value")
        let contentWidth = DIYMetrics.panelWidth
            - DIYMetrics.panelInset * 2
            - DIYMetrics.cardPaddingH * 2
        XCTAssertGreaterThan(contentWidth, 240, "a card must keep a readable content column")
        XCTAssertLessThan(contentWidth, DIYMetrics.panelWidth)
    }

    func testSignalColourIsDistinctAndReadableInBothAppearances() {
        let dark = NSColor(DIYPalette.signal(.dark)).usingColorSpace(.sRGB)
        let light = NSColor(DIYPalette.signal(.light)).usingColorSpace(.sRGB)
        let darkSignal = try? XCTUnwrap(dark)
        let lightSignal = try? XCTUnwrap(light)
        guard let darkSignal, let lightSignal else { return XCTFail("signal colours must convert to sRGB") }

        // The accent must actually differ between appearances: one value reused
        // for both is the classic "washed out in light mode" mistake.
        XCTAssertNotEqual(darkSignal.brightnessComponent, lightSignal.brightnessComponent, accuracy: 0.01)
        // A dark-mode accent has to be light enough to read on glass.
        XCTAssertGreaterThan(darkSignal.brightnessComponent, 0.6)
        // A light-mode accent has to be dark enough to read on white.
        XCTAssertLessThan(lightSignal.brightnessComponent, 0.6)
    }

    func testCardStrokeStrengthensWhenEmphasized() {
        for scheme in [ColorScheme.light, .dark] {
            let resting = NSColor(DIYPalette.cardStroke(scheme)).usingColorSpace(.sRGB)
            let emphasized = NSColor(DIYPalette.cardStroke(scheme, emphasized: true)).usingColorSpace(.sRGB)
            guard let resting, let emphasized else {
                return XCTFail("card strokes must convert to sRGB")
            }
            XCTAssertGreaterThan(
                emphasized.alphaComponent,
                resting.alphaComponent,
                "hover/selection must read stronger than the resting rim"
            )
        }
    }

    func testCardFillsAreSubtleButVisible() {
        for scheme in [ColorScheme.light, .dark] {
            let fill = NSColor(DIYPalette.cardFill(scheme)).usingColorSpace(.sRGB)
            let raised = NSColor(DIYPalette.cardRaisedFill(scheme)).usingColorSpace(.sRGB)
            guard let fill, let raised else { return XCTFail("card fills must convert to sRGB") }
            XCTAssertGreaterThan(fill.alphaComponent, 0.02, "a card has to be visible over glass")
            XCTAssertGreaterThan(raised.alphaComponent, fill.alphaComponent, "raised cards sit above resting ones")
            XCTAssertLessThan(fill.alphaComponent, 0.2, "cards must not swallow the panel background")
        }
    }

    func testReduceMotionSuppressesTheAnimation() {
        XCTAssertNil(DIYMotion.animation(DIYMotion.reveal, reduceMotion: true))
        XCTAssertNotNil(DIYMotion.animation(DIYMotion.reveal, reduceMotion: false))
    }

    func testRowTitleHonoursTheBoldSwitch() {
        // Two distinct fonts: the switch must reach the title, not be a no-op.
        XCTAssertNotEqual(DIYType.rowTitle(bold: true), DIYType.rowTitle(bold: false))
    }
}
