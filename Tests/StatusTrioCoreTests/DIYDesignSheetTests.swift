import AppKit
import SwiftUI
import XCTest
@testable import StatusTrioCore

/// Renders the DIY component language to PNG so a restyle can be reviewed
/// without opening a window.
///
/// The sheet draws the real components (`DIYSectionLabel`, `DIYMetricValue`,
/// `DIYStatusDot`, `diyCard()` and a `SettingsGroup` with `SettingsRow`s), not a
/// mock-up, so what is reviewed is what ships. Writing the files is opt-in:
/// set `DIY_WRITE_DESIGN_SHEET=1` to refresh `docs/design/`.
@MainActor
final class DIYDesignSheetTests: XCTestCase {
    private var outputDirectory: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()   // StatusTrioCoreTests
            .deletingLastPathComponent()   // Tests
            .deletingLastPathComponent()   // repository root
            .appendingPathComponent("docs/design")
    }

    func testDesignSheetRendersInBothAppearances() throws {
        for scheme: ColorScheme in [.light, .dark] {
            let renderer = ImageRenderer(content: sheet(scheme: scheme).environment(\.colorScheme, scheme))
            renderer.scale = 2
            let image = try XCTUnwrap(renderer.cgImage, "the sheet must rasterize in \(scheme)")
            XCTAssertGreaterThan(image.width, 600)
            XCTAssertGreaterThan(image.height, 400)
        }
    }

    func testDesignSheetCanBeWrittenToDocs() throws {
        guard ProcessInfo.processInfo.environment["DIY_WRITE_DESIGN_SHEET"] == "1" else {
            throw XCTSkip("Set DIY_WRITE_DESIGN_SHEET=1 to regenerate docs/design.")
        }
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        for scheme: ColorScheme in [.light, .dark] {
            let renderer = ImageRenderer(content: sheet(scheme: scheme).environment(\.colorScheme, scheme))
            renderer.scale = 2
            let cgImage = try XCTUnwrap(renderer.cgImage)
            let rep = NSBitmapImageRep(cgImage: cgImage)
            let data = try XCTUnwrap(rep.representation(using: .png, properties: [:]))
            let name = scheme == .dark ? "diy-theme-dark.png" : "diy-theme-light.png"
            try data.write(to: outputDirectory.appendingPathComponent(name))
        }
    }

    // MARK: - Sheet

    private func sheet(scheme: ColorScheme) -> some View {
        VStack(alignment: .leading, spacing: DIYMetrics.l) {
            VStack(alignment: .leading, spacing: DIYMetrics.xxs) {
                Text("DIY Design Language")
                    .font(.system(size: 18, weight: .semibold))
                Text(scheme == .dark ? "Dark appearance" : "Light appearance")
                    .font(DIYType.rowSubtitle)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .top, spacing: DIYMetrics.m) {
                card("Metrics") {
                    DIYSectionLabel(text: "SYSTEM", trailing: "live")
                    HStack(spacing: DIYMetrics.l) {
                        metricPair("CPU", "26", "%")
                        metricPair("MEM", "44.5", "%")
                        metricPair("NET", "1.2", "MB/s")
                    }
                    Divider().opacity(0.3)
                    HStack(spacing: DIYMetrics.s) {
                        DIYStatusDot(color: DIYPalette.positive)
                        Text("Nominal").font(DIYType.rowTitle)
                        Spacer()
                        Text("3 engines").font(DIYType.caption).foregroundStyle(.tertiary)
                    }
                }

                card("Rows") {
                    DIYSectionLabel(text: "APPEARANCE")
                    rowRow("Compact row", detail: "battery · link · indicator")
                    rowRow("Three cells", detail: "one capsule, thin dividers")
                    rowRow("Dual link capsules", detail: "battery | link")
                }
            }

            SettingsGroup("Menu bar") {
                SettingsRow(
                    "menubar.rectangle",
                    title: "Status strip",
                    subtitle: "The menu bar draws the same scene as the Dock."
                ) {
                    Text("Three cells").font(DIYType.rowSubtitle).foregroundStyle(.secondary)
                }
                SettingsDivider()
                SettingsRow(
                    "gauge.with.dots.needle.50percent",
                    title: "Reading size",
                    subtitle: "Custom metrics scale from 85% to 120%."
                ) {
                    DIYMetricValue(value: "110", unit: "%", size: 12)
                }
            }
            .frame(width: 420)

            HStack(spacing: DIYMetrics.l) {
                swatch("Signal", DIYPalette.signal(scheme))
                swatch("Positive", DIYPalette.positive)
                swatch("Warning", DIYPalette.warning)
                swatch("Critical", DIYPalette.critical)
            }
        }
        .padding(DIYMetrics.page)
        .frame(width: 700, alignment: .leading)
        .background(background(scheme))
    }

    private func background(_ scheme: ColorScheme) -> some View {
        // The panel composites over glass; the sheet uses the solid panel base so
        // the card wash is judged against the fill it is tuned for.
        Color(nsColor: .windowBackgroundColor)
    }

    private func card<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: DIYMetrics.s) {
            Text(title)
                .font(DIYType.sectionLabel)
                .foregroundStyle(.tertiary)
            content()
        }
        .padding(DIYMetrics.cardPaddingH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .diyCard()
    }

    private func metricPair(_ label: String, _ value: String, _ unit: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label).font(DIYType.caption).foregroundStyle(.secondary)
            DIYMetricValue(value: value, unit: unit, size: 15)
        }
    }

    private func rowRow(_ title: String, detail: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: DIYMetrics.s) {
            Text(title).font(DIYType.rowTitle)
            Spacer(minLength: DIYMetrics.xs)
            Text(detail).font(DIYType.caption).foregroundStyle(.tertiary)
        }
        .padding(.vertical, DIYMetrics.xxs)
        .diyHoverHighlight()
    }

    private func swatch(_ name: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: DIYMetrics.xxs) {
            RoundedRectangle(cornerRadius: DIYRadius.chip, style: .continuous)
                .fill(color)
                .frame(width: 64, height: 28)
            Text(name).font(DIYType.caption).foregroundStyle(.secondary)
        }
    }
}
