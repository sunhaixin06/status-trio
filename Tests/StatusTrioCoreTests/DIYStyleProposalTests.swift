import AppKit
import SwiftUI
import XCTest
@testable import StatusTrioCore

/// Renders the three menu-bar strip style proposals (iOS native, HyperOS,
/// ColorOS) as review sheets. Nothing here ships: this is a proposal board so the
/// look can be agreed on before the real renderer changes.
///
/// Write the sheets with
/// `DIY_WRITE_STYLE_PROPOSALS=1 swift test --filter DIYStyleProposalTests`.
@MainActor
final class DIYStyleProposalTests: XCTestCase {
    private var outputDirectory: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("docs/design/proposals")
    }

    // MARK: - Model

    private enum Style: String, CaseIterable, Identifiable {
        case harmony, hyperOS, colorOS
        var id: String { rawValue }

        var title: String {
            switch self {
            case .harmony: "A · HarmonyOS (鸿蒙)"
            case .hyperOS: "B · Xiaomi HyperOS (澎湃)"
            case .colorOS: "C · OPPO ColorOS"
            }
        }

        var subtitle: String {
            switch self {
            case .harmony: "Soft rounded card, medium digits, line glyphs, HarmonyOS blue accent."
            case .hyperOS: "Rounded capsule, bold rounded digits, filled glyphs, warm orange charging state."
            case .colorOS: "Hairline capsule, light glyphs, green level meter, soft green charging state."
            }
        }
    }

    private enum Layout: String, CaseIterable, Identifiable {
        case inline, unified, connection
        var id: String { rawValue }
        var title: String {
            switch self {
            case .inline: "Inline"
            case .unified: "Unified"
            case .connection: "Connection"
            }
        }
    }

    private enum Moment: String, CaseIterable, Identifiable {
        case normal, charging, muted, lowOffline
        var id: String { rawValue }
        var title: String {
            switch self {
            case .normal: "Normal"
            case .charging: "Charging"
            case .muted: "Muted"
            case .lowOffline: "Low + offline"
            }
        }
    }

    private struct MockState {
        let battery: Int
        let isCharging: Bool
        let isMuted: Bool
        let isLow: Bool
        let isOffline: Bool

        init(_ moment: Moment) {
            switch moment {
            case .normal: (battery, isCharging, isMuted, isLow, isOffline) = (76, false, false, false, false)
            case .charging: (battery, isCharging, isMuted, isLow, isOffline) = (76, true, false, false, false)
            case .muted: (battery, isCharging, isMuted, isLow, isOffline) = (76, false, true, false, false)
            case .lowOffline: (battery, isCharging, isMuted, isLow, isOffline) = (12, false, false, true, true)
            }
        }
    }

    // MARK: - Tests

    func testProposalSheetRenders() throws {
        for dark in [false, true] {
            let renderer = ImageRenderer(content: board(dark: dark))
            renderer.scale = 2
            let image = try XCTUnwrap(renderer.cgImage, "proposal board must rasterize")
            XCTAssertGreaterThan(image.width, 2000)
            XCTAssertGreaterThan(image.height, 1200)
        }
    }

    func testProposalSheetsCanBeWritten() throws {
        guard ProcessInfo.processInfo.environment["DIY_WRITE_STYLE_PROPOSALS"] == "1" else {
            throw XCTSkip("Set DIY_WRITE_STYLE_PROPOSALS=1 to regenerate docs/design/proposals.")
        }
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        for dark in [false, true] {
            let renderer = ImageRenderer(content: board(dark: dark))
            renderer.scale = 2
            let cgImage = try XCTUnwrap(renderer.cgImage)
            let rep = NSBitmapImageRep(cgImage: cgImage)
            let data = try XCTUnwrap(rep.representation(using: .png, properties: [:]))
            let name = dark ? "menubar-styles-dark.png" : "menubar-styles-light.png"
            try data.write(to: outputDirectory.appendingPathComponent(name))
        }
    }

    // MARK: - Board

    private func board(dark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 26) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Menu bar status strip · style proposals")
                    .font(.system(size: 22, weight: .semibold))
                Text(dark ? "Dark menu bar" : "Light menu bar")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                Text("Three layouts × four moments per style. Row four of each block is the compact variant (level bar instead of dots).")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                Text("Tight build: 3–3.5 pt between groups, 4.5 pt inside a capsule, 5 pt capsule padding, 13.5 pt semibold glyphs, ink 0.99 / 0.04.")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }

            currentBlock(dark: dark)

            ForEach(Style.allCases) { style in
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(style.title)
                            .font(.system(size: 15, weight: .semibold))
                        Text(style.subtitle)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    ForEach(Layout.allCases) { layout in
                        HStack(spacing: 14) {
                            Text(layout.title)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.tertiary)
                                .frame(width: 76, alignment: .leading)
                            ForEach(Moment.allCases) { moment in
                                self.stage(style: style, layout: layout, moment: moment, dark: dark, compact: false)
                            }
                        }
                    }
                    HStack(spacing: 14) {
                        Text("Compact")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.tertiary)
                            .frame(width: 76, alignment: .leading)
                        ForEach(Moment.allCases) { moment in
                            self.stage(style: style, layout: .connection, moment: moment, dark: dark, compact: true)
                        }
                    }
                }
            }
        }
        .padding(28)
        .frame(width: 1180, alignment: .leading)
        .background(dark ? Color(white: 0.07) : Color(white: 0.95))
        .environment(\.colorScheme, dark ? .dark : .light)
    }

    /// The strip as it ships in build 124, for comparison. This is the real
    /// renderer, not a mock-up.
    private func currentBlock(dark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("D · Current (build 124)")
                    .font(.system(size: 15, weight: .semibold))
                Text("Shipped renderer: measured glyph offsets, rounded digits, no battery track.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            ForEach(Layout.allCases) { layout in
                HStack(spacing: 14) {
                    Text(layout.title)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.tertiary)
                        .frame(width: 76, alignment: .leading)
                    ForEach(Moment.allCases) { moment in
                        self.currentStage(layout: layout, moment: moment, dark: dark)
                    }
                }
            }
        }
    }

    private func currentStage(layout: Layout, moment: Moment, dark: Bool) -> some View {
        let stripLayout: StatusStripLayout = switch layout {
        case .inline: .inline
        case .unified: .unified
        case .connection: .connection
        }
        let scene = currentScene(layout: stripLayout, moment: moment)
        let appearance = NSAppearance(named: dark ? .darkAqua : .aqua) ?? NSAppearance.currentDrawing()
        let image = StatusStripRenderer.image(scene: scene, size: 23, scale: 2, appearance: appearance, phase: nil)
        return VStack(alignment: .leading, spacing: 3) {
            ZStack(alignment: .trailing) {
                RoundedRectangle(cornerRadius: 6, style: .continuous).fill(menuBarFill(dark: dark))
                if let image {
                    Image(nsImage: image).interpolation(.high)
                        .padding(.trailing, 8)
                }
            }
            .frame(width: 186, height: 34)
            Text(moment.title)
                .font(.system(size: 8))
                .foregroundStyle(.tertiary)
        }
    }

    private func currentScene(layout: StatusStripLayout, moment: Moment) -> IconSceneState {
        let charging = moment == .charging
        let status = StatusSnapshot(
            battery: BatteryStatus(rawPercentage: moment == .lowOffline ? 12 : 76, isPresent: true,
                                   isCharging: charging, isLowPowerMode: false,
                                   isConnectedToPower: charging),
            wifi: WiFiStatus(state: moment == .lowOffline ? .noInternet : .connected, rssi: -40),
            connection: moment == .lowOffline ? .offline : .wifi,
            volume: VolumeStatus(scalar: 0.5, isMuted: moment == .muted, deviceName: "Studio", currentDevice: nil)
        )
        var scene = IconPreviewScene.make(status: MenuBarStatus(snapshot: status), configuration: .standard)
        scene.statusStrip = StatusStrip(layout: layout, snapshot: status, threshold: 20)
        return scene
    }

    /// One menu-bar stage: a fixed 24 pt bar on a menu-bar-coloured plate.
    private func stage(style: Style, layout: Layout, moment: Moment,
                       dark: Bool, compact: Bool) -> some View {
        let state = MockState(moment)
        return VStack(alignment: .leading, spacing: 3) {
            ZStack(alignment: .trailing) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(menuBarFill(dark: dark))
                strip(style: style, layout: layout, state: state, compact: compact, dark: dark)
                    .fixedSize()
                    .padding(.trailing, 8)
            }
            .frame(width: 186, height: 34)
            Text(moment.title)
                .font(.system(size: 8))
                .foregroundStyle(.tertiary)
        }
    }

    private func menuBarFill(dark: Bool) -> Color {
        dark ? Color(white: 0.13) : Color(white: 0.99)
    }

    // MARK: - Strip

    private func strip(style: Style, layout: Layout, state: MockState, compact: Bool, dark: Bool) -> some View {
        let accent = accent(for: style, state: state, dark: dark)
        return HStack(spacing: gap(for: style)) {
            switch layout {
            case .inline:
                // Inline is the no-chrome layout: the glyphs stand on their own.
                clamp(style: style, dark: dark, container: false) {
                    HStack(spacing: 5) {
                        battery(style: style, state: state, accent: accent, dark: dark)
                        network(style: style, state: state, dark: dark)
                        audio(style: style, state: state, dark: dark)
                        meter(style: style, state: state, compact: compact, dark: dark)
                    }
                }
            case .unified:
                clamp(style: style, dark: dark) {
                    HStack(spacing: 4.5) {
                        battery(style: style, state: state, accent: accent, dark: dark)
                        seam(style: style, dark: dark)
                        network(style: style, state: state, dark: dark)
                        seam(style: style, dark: dark)
                        audio(style: style, state: state, dark: dark)
                        meter(style: style, state: state, compact: compact, dark: dark)
                    }
                }
            case .connection:
                clamp(style: style, dark: dark) {
                    battery(style: style, state: state, accent: accent, dark: dark)
                }
                clamp(style: style, dark: dark) {
                    HStack(spacing: 2.5) {
                        network(style: style, state: state, dark: dark)
                        if state.isOffline {
                            // offline keeps the band label hidden
                            EmptyView()
                        } else {
                            Text("5 GHz")
                                .font(bandFont(for: style))
                                .foregroundStyle(ink(dark: dark).opacity(0.75))
                        }
                    }
                }
                audio(style: style, state: state, dark: dark)
                meter(style: style, state: state, compact: compact, dark: dark)
            }
        }
    }

    // MARK: - Elements

    private func battery(style: Style, state: MockState, accent: Color, dark: Bool) -> some View {
        HStack(spacing: 0) {
            if style == .harmony {
                // HarmonyOS keeps a compact battery mark next to the reading.
                Image(systemName: state.isCharging ? "battery.100.bolt" : state.isLow ? "battery.25" : "battery.75percent")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(accent)
            }
            Text("\(state.battery)")
                .font(digitFont(for: style))
                .foregroundStyle(accent)
            Text("%")
                .font(pctFont(for: style))
                .foregroundStyle(accent.opacity(0.8))
            if state.isCharging {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 7.5, weight: .bold))
                    .foregroundStyle(accent)
            }
            if state.isLow {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 7.5, weight: .bold))
                    .foregroundStyle(accent)
            }
        }
    }

    private func network(style: Style, state: MockState, dark: Bool) -> some View {
        Image(systemName: state.isOffline ? "wifi.slash" : "wifi")
            .font(glyphFont(for: style))
            .foregroundStyle(state.isOffline ? Color(red: 0.90, green: 0.30, blue: 0.30) : ink(dark: dark))
    }

    private func audio(style: Style, state: MockState, dark: Bool) -> some View {
        // Filled at a larger size and full ink: the speaker is the one glyph that
        // has to stay legible when the strip shrinks. The extra padding keeps it
        // from merging into the level dots beside it.
        Image(systemName: state.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(ink(dark: dark).opacity(state.isMuted ? 0.62 : 1))
            .padding(.horizontal, 0.8)
    }

    private func meter(style: Style, state: MockState, compact: Bool, dark: Bool) -> some View {
        let filled = state.isMuted ? 0 : state.isLow ? 1 : 3
        let tint: Color = switch style {
        case .colorOS where !state.isMuted: Color(red: 0.13, green: 0.68, blue: 0.42)
        case .harmony where !state.isMuted: Color(red: 0.04, green: 0.35, blue: 0.97)
        default: ink(dark: dark)
        }
        return Group {
            if compact {
                ZStack(alignment: .leading) {
                    Capsule().fill(tint.opacity(0.25)).frame(width: 14, height: 3)
                    Capsule().fill(tint.opacity(0.9)).frame(width: 14 * CGFloat(filled) / 4, height: 3)
                }
                .frame(width: 14, height: 3)
            } else {
                HStack(spacing: 1.3) {
                    ForEach(0..<4, id: \.self) { index in
                        Circle()
                            .fill(index < filled ? tint : tint.opacity(0.25))
                            .frame(width: 2.4, height: 2.4)
                    }
                }
            }
        }
    }

    private func seam(style: Style, dark: Bool) -> some View {
        Rectangle()
            .fill(ink(dark: dark).opacity(0.18))
            .frame(width: 0.6, height: 11)
    }

    // MARK: - Containers

    /// Every layout is wrapped in the style's container, including the inline
    /// one: one continuous surface is what makes the strip read as a single
    /// object instead of a row of loose glyphs.
    @ViewBuilder
    private func clamp<Content: View>(style: Style, dark: Bool, container: Bool = true,
                                      @ViewBuilder content: () -> Content) -> some View {
        switch style {
        case .harmony:
            content()
                .padding(.horizontal, container ? 5 : 0)
                .padding(.vertical, container ? 2.5 : 0)
                .background {
                    if container {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(dark ? Color.white.opacity(0.12) : Color.black.opacity(0.06))
                    }
                }
                .overlay {
                    if container {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(dark ? Color.white.opacity(0.10) : Color.black.opacity(0.06), lineWidth: 0.5)
                    }
                }
        case .hyperOS:
            content()
                .padding(.horizontal, 5)
                .padding(.vertical, 2.5)
                .background(Capsule().fill(dark ? Color.white.opacity(0.13) : Color.black.opacity(0.09)))
        case .colorOS:
            content()
                .padding(.horizontal, 5)
                .padding(.vertical, 2.5)
                .background(Capsule().fill(dark ? Color.white.opacity(0.07) : Color.black.opacity(0.035)))
                .overlay {
                    Capsule().strokeBorder(
                        dark ? Color.white.opacity(0.18) : Color.black.opacity(0.12),
                        lineWidth: 0.6
                    )
                }
        }
    }

    // MARK: - Type & ink

    private func digitFont(for style: Style) -> Font {
        switch style {
        case .harmony: .system(size: 11.5, weight: .medium).monospacedDigit()
        case .hyperOS: .system(size: 12.5, weight: .bold, design: .rounded).monospacedDigit()
        case .colorOS: .system(size: 11.5, weight: .semibold, design: .rounded).monospacedDigit()
        }
    }

    private func pctFont(for style: Style) -> Font {
        switch style {
        case .harmony: .system(size: 9, weight: .medium).monospacedDigit()
        case .hyperOS: .system(size: 8, weight: .bold, design: .rounded).monospacedDigit()
        case .colorOS: .system(size: 8, weight: .semibold, design: .rounded).monospacedDigit()
        }
    }

    private func bandFont(for style: Style) -> Font {
        switch style {
        case .harmony: .system(size: 8.5, weight: .regular).monospacedDigit()
        case .hyperOS: .system(size: 8.5, weight: .semibold, design: .rounded).monospacedDigit()
        case .colorOS: .system(size: 8.5, weight: .medium, design: .rounded).monospacedDigit()
        }
    }

    private func glyphFont(for style: Style) -> Font {
        // Heavier than the first proposal: a 13.5 pt semibold mark holds up on
        // a busy menu bar, where a light glyph disappears.
        switch style {
        case .harmony: .system(size: 13.5, weight: .medium)
        case .hyperOS: .system(size: 13.5, weight: .bold)
        case .colorOS: .system(size: 13.5, weight: .semibold)
        }
    }

    private func gap(for style: Style) -> CGFloat {
        // Tight cluster: the groups read as one unit, not as three separate icons.
        switch style {
        case .harmony: 3
        case .hyperOS: 3
        case .colorOS: 3.5
        }
    }

    private func ink(dark: Bool) -> Color {
        // Brighter than a plain label: menu-bar marks sit on top of wallpaper
        // and need the extra contrast of a near-pure ink.
        dark ? Color(white: 0.99) : Color(white: 0.04)
    }

    private func accent(for style: Style, state: MockState, dark: Bool) -> Color {
        if state.isLow { return Color(red: 0.93, green: 0.26, blue: 0.26) }
        guard state.isCharging else { return ink(dark: dark) }
        switch style {
        case .harmony: return Color(red: 0.04, green: 0.35, blue: 0.97)
        case .hyperOS: return Color(red: 1.0, green: 0.48, blue: 0.0)
        case .colorOS: return Color(red: 0.13, green: 0.68, blue: 0.42)
        }
    }
}
