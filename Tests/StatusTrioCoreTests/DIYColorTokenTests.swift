import AppKit
import SwiftUI
import XCTest

@testable import StatusTrioCore

/// Pins the DIY colour table so the SwiftUI chrome and the Core Graphics strip
/// cannot drift apart, and so a palette edit is a deliberate change here too.
final class DIYColorTokenTests: XCTestCase {
    private func components(_ color: Color) throws -> (Double, Double, Double) {
        let resolved = try XCTUnwrap(NSColor(color).usingColorSpace(.sRGB))
        return (Double(resolved.redComponent),
                Double(resolved.greenComponent),
                Double(resolved.blueComponent))
    }

    func testEveryTokenIsOpaque() {
        for token in DIYColorToken.allCases {
            XCTAssertEqual(DIYColorTable.value(token, dark: false).alpha, 1, token.rawValue)
            XCTAssertEqual(DIYColorTable.value(token, dark: true).alpha, 1, token.rawValue)
        }
    }

    func testSemanticTokensKeepTheirPublishedValues() {
        XCTAssertEqual(DIYColorTable.value(.success, dark: false),
                       DIYColorValue(0.20, 0.72, 0.47))
        XCTAssertEqual(DIYColorTable.value(.warning, dark: false),
                       DIYColorValue(0.92, 0.66, 0.20))
        XCTAssertEqual(DIYColorTable.value(.critical, dark: false),
                       DIYColorValue(0.90, 0.32, 0.32))
        XCTAssertEqual(DIYColorTable.value(.signal, dark: false),
                       DIYColorValue(0.05, 0.45, 0.42))
        XCTAssertEqual(DIYColorTable.value(.signal, dark: true),
                       DIYColorValue(0.36, 0.86, 0.80))
    }

    /// Each drawing language keeps its own accent value; 澎湃 is scheme-independent
    /// by design, 鸿蒙 is not. A palette edit has to change these numbers too.
    func testStripAccentKeepsEachLanguageValue() {
        XCTAssertEqual(DIYColorTable.stripAccent(style: .harmony, dark: false),
                       DIYColorValue(0.04, 0.35, 0.97))
        XCTAssertEqual(DIYColorTable.stripAccent(style: .harmony, dark: true),
                       DIYColorValue(0.30, 0.58, 0.97))
        XCTAssertEqual(DIYColorTable.stripAccent(style: .hyperOS, dark: false),
                       DIYColorValue(1, 0.48, 0))
        XCTAssertEqual(DIYColorTable.stripAccent(style: .hyperOS, dark: true),
                       DIYColorValue(1, 0.48, 0),
                       "The 澎湃 accent is scheme-independent by design")
    }

    func testPaletteStaticsReadFromTheTable() throws {
        let warning = try components(DIYPalette.warning)
        let critical = try components(DIYPalette.critical)
        let positive = try components(DIYPalette.positive)
        XCTAssertEqual(warning.0, 0.92, accuracy: 0.002)
        XCTAssertEqual(warning.1, 0.66, accuracy: 0.002)
        XCTAssertEqual(critical.0, 0.90, accuracy: 0.002)
        XCTAssertEqual(positive.1, 0.72, accuracy: 0.002)
    }
}
