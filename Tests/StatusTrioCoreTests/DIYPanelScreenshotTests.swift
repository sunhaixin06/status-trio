import AppKit
import SwiftUI
import XCTest
@testable import StatusTrioCore

/// Renders the shipping panel views into PNGs for review.
///
/// `ImageRenderer` cannot rasterize a `ScrollView` (it produces an empty image),
/// so this hosts the real view tree in an `NSHostingView`, lays it out at the
/// panel's width, and captures the backing store with `cacheDisplay`. The output
/// is the actual SwiftUI hierarchy the window shows, not a redrawn mock-up.
///
/// Writing is opt-in: `DIY_WRITE_PANEL_SHEET=1`.
@MainActor
final class DIYPanelScreenshotTests: XCTestCase {
    private var outputDirectory: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("docs/design")
    }

    private struct Fixture {
        let panel: StatusPanelViewModel
        let storeFixture: PanelStoreFixture
        let metrics: StatusPanelLayoutMetrics
        let localization: Localization
    }

    private func makeFixture(outputHeight: CGFloat = 720) -> Fixture {
        let storeFixture = PanelStoreFixture()
        let panel = StatusPanelViewModel(
            store: storeFixture.store,
            settings: storeFixture.settings,
            localization: storeFixture.localization,
            actions: StatusPanelActions(),
            updateScheduler: storeFixture.updateScheduler
        )
        let metrics = StatusPanelLayoutMetrics()
        metrics.update(maximumPanelHeight: outputHeight)
        panel.start()
        storeFixture.updateScheduler.runScheduled()
        return Fixture(
            panel: panel,
            storeFixture: storeFixture,
            metrics: metrics,
            localization: storeFixture.localization
        )
    }

    private func panelView(_ fixture: Fixture, host: StatusPopoverView.Host) -> some View {
        StatusPopoverView(
            panel: fixture.panel,
            scrollTargets: PopoverScrollTargets(),
            layoutMetrics: fixture.metrics,
            requestWiFiNameAccess: {},
            requestBluetoothAuthorization: {},
            openBatterySettings: {},
            openAppBatterySettings: {},
            openWiFiSettings: {},
            openNetworkSettings: {},
            openSharingSettings: {},
            openLocationSettings: {},
            openBluetoothSettings: {},
            openBluetoothPermissionSettings: {},
            openSettings: {},
            openSoundSettings: {},
            openSoundInputSettings: {},
            openDisplaySettings: {},
            openKeyboardSettings: {},
            quit: {},
            host: host
        )
        .environmentObject(fixture.localization)
    }

    /// Hosts the view at the panel's width, measures its natural height, then
    /// captures the backing store. The panel window paints glass behind the
    /// content; the capture uses the window background colour instead so the
    /// content layer is judged on the fill it is tuned against.
    private func capture<V: View>(
        _ view: V,
        width: CGFloat = DIYMetrics.panelWidth,
        appearance name: NSAppearance.Name
    ) throws -> Data {
        let isDark = name == .darkAqua
        let composed = view
            .environment(\.colorScheme, isDark ? ColorScheme.dark : .light)
            .background(Color(nsColor: .windowBackgroundColor))

        let host = NSHostingView(rootView: composed)
        host.appearance = NSAppearance(named: name)
        let wide = NSSize(width: width, height: 2_000)
        host.frame = NSRect(origin: .zero, size: wide)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: wide),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.appearance = NSAppearance(named: name)
        window.backgroundColor = .windowBackgroundColor
        window.contentView = host
        window.layoutIfNeeded()
        host.layoutSubtreeIfNeeded()

        // The panel hugs its content: capture the natural height, not the
        // measurement budget.
        let fitting = host.fittingSize
        let height = min(max(120, ceil(fitting.height)), wide.height)
        host.frame = NSRect(x: 0, y: 0, width: width, height: height)
        window.setContentSize(NSSize(width: width, height: height))
        host.layoutSubtreeIfNeeded()

        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else {
            throw XCTSkip("No backing store for the hosted view")
        }
        host.cacheDisplay(in: host.bounds, to: rep)
        guard let data = rep.representation(using: .png, properties: [:]) else {
            throw XCTSkip("PNG encoding failed")
        }
        return data
    }

    func testPanelViewsRenderToBackingStore() throws {
        let fixture = makeFixture()
        defer { fixture.panel.stop(); fixture.storeFixture.store.stop() }

        let light = try capture(panelView(fixture, host: .primary), appearance: .aqua)
        XCTAssertGreaterThan(light.count, 2_000, "the captured summary must contain pixels, not an empty pane")
    }

    /// The DIY status strip itself: every layout in four states, on both
    /// menu-bar backgrounds. Rendered through `StatusStripRenderer`, the same
    /// call the status item uses.
    private func stripSheet(dark: Bool, store: SettingsStore) -> some View {
        VStack(alignment: .leading, spacing: DIYMetrics.m) {
            Text("Menu bar status strip").font(DIYType.panelTitle)
            ForEach(StatusStripStyle.allCases) { style in
                VStack(alignment: .leading, spacing: DIYMetrics.xs) {
                    Text(style == .harmony ? "HarmonyOS (default)" : "HyperOS")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                    ForEach(StatusStripLayout.allCases) { layout in
                        HStack(spacing: DIYMetrics.s) {
                            Text(layout.rawValue.capitalized)
                                .font(DIYType.caption)
                                .foregroundStyle(.tertiary)
                                .frame(width: 66, alignment: .leading)
                            ForEach(MenuBarAppearanceScenario.allCases) { scenario in
                                self.stripChip(
                                    scene: Self.scene(layout: layout, style: style,
                                                      scenario: scenario, store: store),
                                    dark: dark
                                )
                            }
                        }
                    }
                }
            }
        }
        .padding(DIYMetrics.l)
        .frame(width: 760, alignment: .leading)
        .background(dark ? Color(white: 0.08) : Color(white: 0.96))
    }

    private static func scene(layout: StatusStripLayout, style: StatusStripStyle,
                              scenario: MenuBarAppearanceScenario, store: SettingsStore) -> IconSceneState {
        let previous = store.statusStripStyle
        store.statusStripStyle = style
        defer { store.statusStripStyle = previous }
        return MenuBarAppearancePreview.scene(layout: layout, scenario: scenario, store: store)
    }

    private func stripChip(scene: IconSceneState, dark: Bool) -> some View {
        let appearance = NSAppearance(named: dark ? .darkAqua : .aqua) ?? NSAppearance.currentDrawing()
        let image = StatusStripRenderer.image(
            scene: scene, size: 17, scale: 2, appearance: appearance, phase: nil
        )
        return ZStack {
            RoundedRectangle(cornerRadius: DIYRadius.chip, style: .continuous)
                .fill(dark ? Color(white: 0.16) : Color(red: 0.92, green: 0.93, blue: 0.94))
            if let image {
                Image(nsImage: image).interpolation(.high)
            } else {
                Text("—").font(DIYType.caption).foregroundStyle(.secondary)
            }
        }
        .frame(width: 152, height: 28)
    }

    func testPanelScreenshotsCanBeWritten() throws {
        guard ProcessInfo.processInfo.environment["DIY_WRITE_PANEL_SHEET"] == "1" else {
            throw XCTSkip("Set DIY_WRITE_PANEL_SHEET=1 to regenerate docs/design/diy-panel-*.png.")
        }
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

        let appearances: [(String, NSAppearance.Name)] = [("light", .aqua), ("dark", .darkAqua)]
        for (schemeName, appearance) in appearances {
            let summary = makeFixture()
            defer { summary.panel.stop(); summary.storeFixture.store.stop() }
            let data = try capture(panelView(summary, host: .primary), appearance: appearance)
            try data.write(to: outputDirectory.appendingPathComponent("diy-panel-summary-\(schemeName).png"))

            // The DIY appearance workbench is the Settings surface that previews
            // the same status strip, so it belongs in the same review set.
            let suite = "DIYPanelScreenshotTests.\(UUID())"
            let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let store = SettingsStore(defaults: defaults, systemChargeLimit: { nil })
            store.statusStripLayout = .connection
            let settingsData = try capture(
                MenuBarAppearanceSettings(store: store)
                    .environmentObject(summary.localization),
                width: 620,
                appearance: appearance
            )
            try settingsData.write(
                to: outputDirectory.appendingPathComponent("diy-settings-appearance-\(schemeName).png")
            )

            let isDark = schemeName == "dark"
            let stripData = try capture(stripSheet(dark: isDark, store: store), width: 760, appearance: appearance)
            try stripData.write(
                to: outputDirectory.appendingPathComponent("diy-strip-\(schemeName).png")
            )
        }
    }
}
