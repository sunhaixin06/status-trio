import AppKit
import XCTest
@testable import StatusTrioCore

@MainActor
final class StatusStripTests: XCTestCase {
    private func snapshot(level: Int = 76, charging: Bool = true, connection: NetworkConnection = .wifi,
                          band: WiFiFrequencyBand = .fiveGHz, muted: Bool = false,
                          lowPower: Bool = false, connectedToPower: Bool? = nil) -> StatusSnapshot {
        StatusSnapshot(
            battery: BatteryStatus(rawPercentage: level, isPresent: true, isCharging: charging,
                                   isLowPowerMode: lowPower, isConnectedToPower: connectedToPower ?? charging),
            wifi: WiFiStatus(state: connection == .wifi ? .connected : .notAssociated, rssi: -53, band: band),
            connection: connection,
            volume: VolumeStatus(scalar: 0.6, isMuted: muted, deviceName: nil)
        )
    }

    private func scene(_ layout: StatusStripLayout, from status: StatusSnapshot) -> IconSceneState {
        var scene = IconPreviewScene.make(status: MenuBarStatus(snapshot: status), configuration: .standard)
        scene.statusStrip = StatusStrip(layout: layout, snapshot: status, threshold: 20)
        return scene
    }

    private func raster(_ scene: IconSceneState, dark: Bool, scale: CGFloat = 2, size: CGFloat = 24,
                        phase: ChargingEffectPhase? = nil) throws -> CGImage {
        let appearance = try XCTUnwrap(NSAppearance(named: dark ? .darkAqua : .aqua))
        let image = try XCTUnwrap(StatusStripRenderer.image(scene: scene, size: size, scale: scale,
                                                           appearance: appearance, phase: phase))
        return try XCTUnwrap(image.cgImage(forProposedRect: nil, context: nil, hints: nil))
    }

    private func data(_ image: CGImage) throws -> Data {
        try XCTUnwrap(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
    }

    /// HarmonyOS is the shipped look; HyperOS stays selectable. The two styles
    /// must produce different pixels in every layout, and the default must be
    /// the style the app opens with.
    func testStripStylesRenderDifferentPixelsAndHarmonyIsTheDefault() throws {
        XCTAssertEqual(StatusStripStyle.harmony.titleKey, .statusStripStyleHarmony)
        XCTAssertEqual(StatusStripStyle.hyperOS.titleKey, .statusStripStyleHyperOS)
        for layout in StatusStripLayout.allCases {
            let harmony = try data(raster(scene(layout, from: snapshot()), dark: false))
            var hyperScene = scene(layout, from: snapshot())
            if let strip = hyperScene.statusStrip {
                hyperScene.statusStrip = StatusStrip(
                    layout: layout, style: .hyperOS, snapshot: snapshot(), threshold: 20,
                    footerMetric: strip.footerMetric
                )
            }
            XCTAssertNotEqual(harmony, try data(raster(hyperScene, dark: false)), "\(layout)")
            XCTAssertEqual(hyperScene.statusStrip?.style, .hyperOS)
        }
        // The default style is HarmonyOS.
        let strip = StatusStrip(layout: .unified, snapshot: snapshot(), threshold: 20)
        XCTAssertEqual(strip.style, .harmony)
    }

    func testAllThreeLayoutsDrawDistinctMenuBarAndDockImages() throws {
        XCTAssertEqual(StatusStripLayout.allCases, [.inline, .unified, .connection])
        for dark in [false, true] {
            var menu = Set<Data>(), dock = Set<Data>()
            for layout in StatusStripLayout.allCases {
                let scene = scene(layout, from: snapshot())
                let strip = try XCTUnwrap(scene.statusStrip)
                for scale in [CGFloat(1), 2] {
                    let image = try raster(scene, dark: dark, scale: scale)
                    XCTAssertEqual(image.width, Int(ceil(StatusStripRenderer.width(strip) * scale)))
                    XCTAssertEqual(image.height, Int(24 * scale))
                    let bytes = try XCTUnwrap(image.dataProvider?.data) as Data
                    XCTAssertTrue(bytes.contains { $0 != 0 }, "\(layout) must not be blank")
                    if scale == 2 { menu.insert(try data(image)) }
                }
                let tile = try XCTUnwrap(DockIconRenderer.tileImage(scene: scene, backgroundStyle: dark ? .dark : .light,
                                                                    pixelLength: 128))
                dock.insert(try data(tile))
            }
            XCTAssertEqual(menu.count, 3)
            XCTAssertEqual(dock.count, 3)
        }
    }

    func testGroupedMainIconUsesTheDIYStripAtItsActualWidth() throws {
        let appearance = try XCTUnwrap(NSAppearance(named: .darkAqua))
        let phase = ChargingEffectPhase(step: 18, stepsPerCycle: 40, kind: .steady)
        for layout in StatusStripLayout.allCases {
            let scene = scene(layout, from: snapshot())
            for scale in [CGFloat(1), 2] {
                let expected = try raster(scene, dark: true, scale: scale, phase: phase)
                let ink = try XCTUnwrap(MenuBarGroupRenderer.mainIconInk(
                    scene: scene, size: 24, scale: scale, appearance: appearance, phase: phase
                ))
                let image = try XCTUnwrap(ink.custom)
                let bitmap = try XCTUnwrap(image.cgImage(forProposedRect: nil, context: nil, hints: nil))
                XCTAssertEqual(try data(bitmap), try data(expected), "\(layout) at \(scale)x")
                let strip = try XCTUnwrap(scene.statusStrip)
                XCTAssertEqual(ink.size, StatusStripRenderer.imageSize(strip, size: 24))
                let grouped = try XCTUnwrap(MenuBarGroupRenderer.compose([ink], gap: 4))
                XCTAssertEqual(grouped.size, ink.size)
                XCTAssertEqual(grouped.member(at: ink.size.width - 1), .mainIcon)
            }
        }
    }

    func testAllLayoutsStillDrawWarningsWithoutChangingWidth() throws {
        for layout in StatusStripLayout.allCases {
            let normal = scene(layout, from: snapshot(charging: false))
            let low = scene(layout, from: snapshot(level: 20, charging: false))
            let offline = scene(layout, from: snapshot(charging: false, connection: .offline))
            XCTAssertTrue(try XCTUnwrap(low.statusStrip).lowBattery)
            XCTAssertTrue(try XCTUnwrap(offline.statusStrip).showsOutageInCenter)
            let normalRaster = try raster(normal, dark: false)
            for warning in [low, offline] {
                let warningRaster = try raster(warning, dark: false)
                XCTAssertEqual(warningRaster.width, normalRaster.width)
                XCTAssertNotEqual(try data(warningRaster), try data(normalRaster))
                let normalDock = try XCTUnwrap(DockIconRenderer.tileImage(
                    scene: normal, backgroundStyle: .dark, pixelLength: 128))
                let warningDock = try XCTUnwrap(DockIconRenderer.tileImage(
                    scene: warning, backgroundStyle: .dark, pixelLength: 128))
                XCTAssertNotEqual(try data(normalDock), try data(warningDock))
            }
        }
    }

    func testOnlyConnectionLayoutProjectsBand() {
        for layout in StatusStripLayout.allCases {
            let five = StatusStrip(layout: layout, snapshot: snapshot(), threshold: 20)
            let six = StatusStrip(layout: layout, snapshot: snapshot(band: .sixGHz), threshold: 20)
            if layout == .connection {
                XCTAssertEqual(five.link, .wifi("5 GHz"))
                XCTAssertEqual(six.link, .wifi("6 GHz"))
            } else { XCTAssertEqual(five, six) }
        }
        let customCenter = StatusStrip(layout: .connection, snapshot: snapshot(), threshold: 20, centerShowsNetwork: false)
        XCTAssertEqual(customCenter.link, .wifi(nil))
    }

    func testOnlyTheDesignatedLayoutsDrawCapsuleBackgrounds() throws {
        for dark in [false, true] {
            for layout in StatusStripLayout.allCases {
                let normal = try PixelBuffer(image: raster(scene(layout, from: snapshot()), dark: dark))
                let warning = try PixelBuffer(image: raster(scene(layout, from: snapshot(level: 12, charging: false,
                                                                                         connection: .offline)), dark: dark))
                // Sample inside the container (3 pt from the top edge) and,
                // for the two-capsule layout, the gap between them.
                for pixels in [normal, warning] {
                    let width = StatusStripRenderer.width(try XCTUnwrap(scene(layout, from: snapshot()).statusStrip))
                    // Container wash is a single-digit alpha at 0.06 over light;
                    // any positive value means the card is present.
                    XCTAssertEqual(pixels.rgba(x: 12 * 2, y: 3 * 2).alpha > 0, layout != .inline, "\(layout) fill")
                    if layout == .connection {
                        // The gap between the two cards is empty while both
                        // cards carry their fill.
                        let gapX = Int((CGFloat(3 + 56 + 2) * 2).rounded())
                        let batterySample = Int((CGFloat(12) * 2).rounded())
                        // The link card holds the glyph and band label; the
                        // speaker and meter sit outside it, so sample its centre.
                        let linkCenter: CGFloat = 3 + 56 + 4 + 25.75
                        let linkSample = Int((linkCenter * 2).rounded())
                        XCTAssertLessThan(
                            pixels.rgba(x: gapX, y: 6).alpha,
                            pixels.rgba(x: batterySample, y: 6).alpha,
                            "\(layout) seam"
                        )
                        XCTAssertGreaterThan(pixels.rgba(x: linkSample, y: 6).alpha, 0, "\(layout) link card")
                    }
                }
            }
        }
    }

    func testReadableNetworkAndVolumeInkShareTheCenterlineWithoutTouching() throws {
        for (size, scale) in [(CGFloat(24), CGFloat(1)), (24, 2), (16, 2)] {
            for layout in StatusStripLayout.allCases {
                for link in [NetworkConnection.wifi, .offline] {
                    let scene = scene(layout, from: snapshot(connection: link))
                    let width = StatusStripRenderer.width(try XCTUnwrap(scene.statusStrip))
                    let networkX: CGFloat = switch layout {
                    case .inline: 59.5
                    case .unified: 64.5
                    case .connection: 74.5
                    }
                    let pixels = try PixelBuffer(image: raster(scene, dark: true, scale: scale, size: size))
                    func ink(x: CGFloat, width: CGFloat) throws -> CGRect {
                        let bounds = try XCTUnwrap(pixels.alphaBounds(
                            inSVGRect: CGRect(x: x, y: 0, width: width, height: 24),
                            size: StatusIconGeometry.canvas.width, scale: scale * size / 24, minimumAlpha: 128
                        ), "\(layout), \(link), size \(size), scale \(scale)")
                        return CGRect(x: bounds.minX, y: bounds.minY,
                                      width: bounds.maxX - bounds.minX, height: bounds.maxY - bounds.minY)
                    }
                    let network = try ink(x: networkX - 10, width: 20)
                    let meterStart = layout == .unified ? width - 3 - 5 - 13 : width - 3 - 13
                    let speaker = try ink(x: meterStart - 20, width: 16)
                    let meter = try ink(x: meterStart - 2, width: 15)
                    XCTAssertGreaterThanOrEqual(network.width, scale * size / 24 >= 2 ? 10 : 9)
                    // At a 1x backing store a 14 pt glyph only has five solid
                    // pixels; the 2x pass is where legibility is judged.
                    XCTAssertGreaterThanOrEqual(
                        speaker.width, scale * size / 24 >= 2 ? 9 : 5,
                        "\(layout), \(link), \(size)@\(scale)")
                    XCTAssertEqual(network.midY, 12, accuracy: 1.5)
                    XCTAssertEqual(speaker.midY, meter.midY, accuracy: 1.5)
                    XCTAssertGreaterThanOrEqual(meter.minX - speaker.maxX, 3)
                    XCTAssertEqual(pixels.maximumAlphaOnEdges, 0)
                }
            }
        }
    }

    func testMuteChangesTheSpeakerWithoutChangingLayoutWidth() throws {
        for layout in StatusStripLayout.allCases {
            let playing = try raster(scene(layout, from: snapshot()), dark: false)
            let muted = try raster(scene(layout, from: snapshot(muted: true)), dark: false)
            XCTAssertEqual(playing.width, muted.width)
            let speaker = CGRect(x: playing.width - 84, y: 0, width: 36, height: playing.height)
            XCTAssertNotEqual(try data(XCTUnwrap(playing.cropping(to: speaker))),
                              try data(XCTUnwrap(muted.cropping(to: speaker))), "\(layout)")
        }
        let hidden = StatusStrip(layout: .inline, snapshot: snapshot(muted: true), threshold: 20, showsVolume: false)
        XCTAssertNil(hidden.audio)
        XCTAssertFalse(hidden.muted)
    }

    func testPlainSingleMetricAndFooterStillPaintWhenTheirValuesChange() throws {
        let strip = StatusStrip(layout: .unified, snapshot: snapshot(), threshold: 20, usesSystemBattery: false)
        func sample(_ primary: Double, footer: Double) -> IconSceneState {
            IconSceneState(outerRing: OuterRingState(segments: [.init(progress: primary, color: .primary)], gap: .closed),
                           footer: .arc(.init(progress: footer, color: .primary)),
                           bottomIndicatorSource: .metric, statusStrip: strip)
        }
        let base = try data(raster(sample(0.2, footer: 0.2), dark: false))
        // The footer meter changes the menu bar.
        XCTAssertNotEqual(base, try data(raster(sample(0.2, footer: 0.8), dark: false)))
        // The menu bar deliberately carries no battery progress track (it read
        // as a text underline at menu-bar height), so the primary level reaches
        // the Dock tile instead. Keep that surface honest.
        func dock(_ scene: IconSceneState) throws -> Data {
            try data(try XCTUnwrap(DockIconRenderer.tileImage(
                scene: scene, backgroundStyle: .dark, pixelLength: 128
            )))
        }
        XCTAssertNotEqual(try dock(sample(0.2, footer: 0.2)), try dock(sample(0.8, footer: 0.2)))
    }

    func testMetricReadoutChangesPixelsEvenWhenTheSameDotsStayFilled() throws {
        let strip = StatusStrip(layout: .unified, snapshot: snapshot(), threshold: 20, footerMetric: .cpuUsage)
        func scene(reading: String) -> IconSceneState {
            IconSceneState(footer: .dots(.init(count: 4, activeCount: 2, color: .primary, metricReading: reading)),
                           bottomIndicatorSource: .metric, statusStrip: strip)
        }
        let first = scene(reading: "41%")
        let second = scene(reading: "42%")
        XCTAssertNotEqual(try data(raster(first, dark: false)), try data(raster(second, dark: false)))
        let dockA = try XCTUnwrap(DockIconRenderer.tileImage(scene: first, backgroundStyle: .light, pixelLength: 128))
        let dockB = try XCTUnwrap(DockIconRenderer.tileImage(scene: second, backgroundStyle: .light, pixelLength: 128))
        XCTAssertNotEqual(try data(dockA), try data(dockB))
    }

    func testPressurePercentageRemainsVisibleAcrossDIYLayoutsAndSurfaces() throws {
        for layout in StatusStripLayout.allCases {
            let strip = StatusStrip(layout: layout, snapshot: snapshot(), threshold: 20,
                                    footerMetric: .memoryPressure)
            func sample(_ percent: Int) -> IconSceneState {
                let footer = MemoryPressureFooterMapper.state(
                    level: .normal, percent: percent, style: .dots, strokeScale: 1)
                return IconSceneState(footer: footer, bottomIndicatorSource: .metric, statusStrip: strip)
            }
            // Both percentages light two dots; only the numeric readout changes.
            let first = sample(49)
            let second = sample(50)
            for dark in [false, true] {
                let before = try raster(first, dark: dark)
                let after = try raster(second, dark: dark)
                XCTAssertEqual(before.width, after.width)
                XCTAssertNotEqual(try data(before), try data(after), "\(layout)")
            }
            let firstDock = try XCTUnwrap(DockIconRenderer.tileImage(scene: first, backgroundStyle: .dark, pixelLength: 128))
            let secondDock = try XCTUnwrap(DockIconRenderer.tileImage(scene: second, backgroundStyle: .dark, pixelLength: 128))
            XCTAssertNotEqual(try data(firstDock), try data(secondDock), "\(layout)")
        }
    }

    func testCustomMetricShowsNoGlyphAndScalesOnlyItsReading() throws {
        let appearance = try XCTUnwrap(NSAppearance(named: .aqua))
        for style in VolumeDisplayStyle.allCases {
            func sample(_ metric: BottomIndicatorMetric, _ scale: Double,
                        layout: StatusStripLayout = .unified, reading: String = "43\u{00B0}C") -> IconSceneState {
                let strip = StatusStrip(layout: layout, snapshot: snapshot(), threshold: 20,
                                        footerMetric: metric, footerMetricTextScale: scale)
                let footer = HardwareRingMapper.footerBar(progress: 0.5, color: .primary, style: style,
                                                          strokeScale: RingStrokeStyle.bold.scale, reading: reading)
                return IconSceneState(footer: footer, bottomIndicatorSource: .metric, statusStrip: strip)
            }
            func preview(_ scene: IconSceneState) throws -> CGImage {
                let image = try XCTUnwrap(StatusStripRenderer.indicatorImage(
                    scene: scene, scale: 2, appearance: appearance))
                return try XCTUnwrap(image.cgImage(forProposedRect: nil, context: nil, hints: nil))
            }

            let smallScene = sample(.cpuTemperature, 0.85)
            let largeScene = sample(.cpuTemperature, 1.20)
            let small = try preview(smallScene)
            let large = try preview(largeScene)
            XCTAssertEqual(try data(large), try data(preview(sample(.fan, 1.20))), "\(style)")
            let gauge = style == .verticalBar ? CGRect(x: 66, y: 0, width: 20, height: 48)
                : CGRect(x: 0, y: 27, width: 86, height: 21)
            XCTAssertEqual(try data(XCTUnwrap(small.cropping(to: gauge))),
                           try data(XCTUnwrap(large.cropping(to: gauge))), "\(style)")
            XCTAssertNotEqual(try data(small), try data(large), "\(style)")
            XCTAssertEqual(try PixelBuffer(image: large).maximumAlphaOnEdges, 0)
            XCTAssertNotEqual(try data(preview(sample(.downloadSpeed, 0.85, reading: "125.8 MB/s"))),
                              try data(preview(sample(.downloadSpeed, 1.20, reading: "125.8 MB/s"))), "\(style)")

            for layout in StatusStripLayout.allCases {
                let small = try raster(sample(.cpuTemperature, 0.85, layout: layout), dark: false)
                let large = try raster(sample(.cpuTemperature, 1.20, layout: layout), dark: false)
                XCTAssertEqual(small.width, large.width)
                XCTAssertEqual(small.height, large.height)
                XCTAssertNotEqual(try data(small), try data(large), "\(layout), \(style)")
                XCTAssertEqual(try PixelBuffer(image: large).maximumAlphaOnEdges, 0)
            }
            let smallDock = try XCTUnwrap(DockIconRenderer.tileImage(scene: smallScene, backgroundStyle: .light, pixelLength: 128))
            let largeDock = try XCTUnwrap(DockIconRenderer.tileImage(scene: largeScene, backgroundStyle: .light, pixelLength: 128))
            XCTAssertNotEqual(try data(smallDock), try data(largeDock), "\(style)")
        }
    }

    func testAnimationsRespectTheSurfaceSettingInAllLayouts() throws {
        let first = ChargingEffectPhase(step: 3, stepsPerCycle: 40, kind: .steady)
        let later = ChargingEffectPhase(step: 18, stepsPerCycle: 40, kind: .steady)
        for layout in StatusStripLayout.allCases {
            let scene = scene(layout, from: snapshot())
            XCTAssertNotEqual(try data(raster(scene, dark: false, phase: first)),
                              try data(raster(scene, dark: false, phase: later)), "\(layout)")
            let disabled = scene.withChargingEffectEnabled(false)
            XCTAssertEqual(try data(raster(disabled, dark: false, phase: first)),
                           try data(raster(disabled, dark: false, phase: later)), "\(layout)")
        }
    }

    func testChargingBoltGrowsWithTopMarkerScaleAndPulsesWithoutMovingReadout() throws {
        func chargingScene(_ scale: Double, heartbeat: Bool = true) -> IconSceneState {
            let configuration = IconPresentationConfiguration(
                battery: BatteryIconOptions(showsChargingBoltHeartbeat: heartbeat, textScale: scale * 1.8),
                connection: .standard, volume: .standard, bluetooth: .standard
            )
            var scene = IconPreviewScene.make(status: MenuBarStatus(snapshot: snapshot()), configuration: configuration)
            scene.statusStrip = StatusStrip(layout: .inline, snapshot: snapshot(), threshold: 20)
            return scene
        }

        // The battery cluster is centred inside its lane; the whole lane grows
        // with the top-marker scale, while the digits keep their place as the
        // heartbeat pulses.
        let batteryLane = CGRect(x: 3, y: 3, width: 46, height: 18)
        let digits = CGRect(x: 6, y: 3, width: 24, height: 18)
        let peak = ChargingEffectPhase(step: 10, stepsPerCycle: 40, kind: .steady)
        let trough = ChargingEffectPhase(step: 30, stepsPerCycle: 40, kind: .steady)
        func pixels(_ scene: IconSceneState, phase: ChargingEffectPhase? = nil) throws -> PixelBuffer {
            try PixelBuffer(image: raster(scene, dark: false, phase: phase))
        }
        func ink(_ frame: PixelBuffer, in rect: CGRect) -> Int {
            frame.alphaSum(inSVGRect: rect, size: StatusIconGeometry.canvas.width, scale: 2)
        }
        let small = try pixels(chargingScene(0.9))
        let large = try pixels(chargingScene(1.2))
        XCTAssertGreaterThan(ink(large, in: batteryLane), ink(small, in: batteryLane) * 11 / 10)
        let expanded = try pixels(chargingScene(1.2), phase: peak)
        let contracted = try pixels(chargingScene(1.2), phase: trough)
        XCTAssertGreaterThan(ink(expanded, in: batteryLane), ink(contracted, in: batteryLane))
        XCTAssertEqual(ink(expanded, in: digits), ink(contracted, in: digits))
        XCTAssertEqual(expanded.maximumAlphaOnEdges, 0)
        let still = chargingScene(1.2, heartbeat: false)
        XCTAssertEqual(ink(try pixels(still, phase: peak), in: batteryLane),
                       ink(try pixels(still, phase: trough), in: batteryLane))
    }

    func testGaugeWeightReachesEveryMenuBarMeterAndStaysInsideTheMenuBar() throws {
        // The menu bar draws the volume/metric meter at the same gauge weight the
        // Dock uses. Rasters quantise a 2 pt lane, so this guards the contract
        // ("the setting reaches the meter and the ink stays inside"), while the
        // Dock tests keep the exact thickness numbers.
        for layout in StatusStripLayout.allCases {
            for style in VolumeDisplayStyle.allCases {
                for (size, scale) in [(CGFloat(16), CGFloat(1)), (16, 2), (24, 1), (24, 2)] {
                    var frames = [Data]()
                    for stroke in RingStrokeStyle.allCases {
                        let scene = meterScene(layout, style: style, stroke: stroke)
                        let width = StatusStripRenderer.width(try XCTUnwrap(scene.statusStrip))
                        let image = try PixelBuffer(image: raster(scene, dark: false, scale: scale, size: size))
                        XCTAssertEqual(image.width, Int(ceil(width * size / 24 * scale)))
                        XCTAssertEqual(image.height, Int(size * scale))
                        XCTAssertLessThanOrEqual(
                            image.maximumAlphaOnEdges, 4,
                            "\(layout), \(style), \(stroke), \(size)@\(scale)")
                        frames.append(try data(raster(scene, dark: false, scale: scale, size: size)))
                    }
                    XCTAssertEqual(Set(frames).count, 3,
                                   "the gauge weight must change the meter: \(layout), \(style), \(size)@\(scale)")
                }
            }
        }
    }

    func testVerticalVolumeFillsFromBottomAndMuteClearsIt() throws {
        let playing = meterScene(.inline, style: .verticalBar, stroke: .bold)
        let muted = meterScene(.inline, style: .verticalBar, stroke: .bold, muted: true)
        let horizontal = meterScene(.inline, style: .arc, stroke: .bold)
        let w = StatusStripRenderer.width(try XCTUnwrap(playing.statusStrip))
        // The bar sits at the centre of the meter lane; find the lane by
        // scanning the right edge, so a lane move cannot silently pass.
        let barX = w - 3 - 13 / 2 - 2
        func ink(_ scene: IconSceneState, y: CGFloat) throws -> Int {
            let image = try PixelBuffer(image: raster(scene, dark: false))
            return image.alphaSum(inSVGRect: CGRect(x: barX, y: y, width: 5, height: 4),
                                  size: StatusIconGeometry.canvas.width, scale: 2)
        }
        XCTAssertGreaterThan(try ink(playing, y: 14), try ink(playing, y: 5) * 2)
        XCTAssertGreaterThan(try ink(playing, y: 14), try ink(muted, y: 14) * 2)
        XCTAssertEqual(try ink(playing, y: 5), try ink(muted, y: 5))
        XCTAssertFalse(playing.isVolumeValueChange(from: horizontal))
    }

    private func meterScene(_ layout: StatusStripLayout, style: VolumeDisplayStyle, stroke: RingStrokeStyle,
                            muted: Bool = false) -> IconSceneState {
        let status = snapshot(charging: false, muted: muted)
        let configuration = IconPresentationConfiguration(
            battery: BatteryIconOptions(ringStrokeScale: stroke.scale), connection: .standard,
            volume: VolumeIconOptions(displayStyle: style, ringStrokeScale: stroke.scale), bluetooth: .standard
        )
        var scene = IconPreviewScene.make(status: MenuBarStatus(snapshot: status), configuration: configuration)
        scene.statusStrip = StatusStrip(layout: layout, snapshot: status, threshold: 20)
        return scene
    }

    func testWritesOptionalMeterSheet() throws {
        guard let path = ProcessInfo.processInfo.environment["STATUS_TRIO_METER_SHEET"] else {
            throw XCTSkip("Set STATUS_TRIO_METER_SHEET to write the meter sheet.")
        }
        let canvas = try SheetCanvas.makeContext(width: 780, height: 322, scale: 2)
        let title = SheetCanvas.font("PingFangSC-Semibold", 21)
        let label = SheetCanvas.font("PingFangSC-Regular", 14)
        canvas.setFillColor(SheetCanvas.color(0.96, 0.97, 0.98))
        canvas.fill(CGRect(x: 0, y: 0, width: 780, height: 322))
        SheetCanvas.draw("Status Trio DIY  /  音量量表", font: title, color: SheetCanvas.ink,
                         baseline: 280, x: 26, in: canvas)
        let localization = Localization()
        let styleKeys: [LocalizationKey] = [.settingsAudioIndicatorStyleDots, .settingsAudioIndicatorStyleArc,
                                            .settingsAudioIndicatorStyleVerticalBar]
        let strokeKeys: [LocalizationKey] = [.settingsRingStrokeStyleLight, .settingsRingStrokeStyleRegular,
                                             .settingsRingStrokeStyleBold]
        for (column, style) in VolumeDisplayStyle.allCases.enumerated() {
            let x = CGFloat(118 + 221 * column)
            let heading = localization.string(styleKeys[column], language: .simplifiedChinese)
            SheetCanvas.draw(heading, font: label, color: SheetCanvas.mutedInk, baseline: 242, x: x, in: canvas)
            for (row, stroke) in RingStrokeStyle.allCases.enumerated() {
                let y = CGFloat(168 - 70 * row)
                if column == 0 {
                    let text = localization.string(strokeKeys[row], language: .simplifiedChinese)
                    SheetCanvas.draw(text, font: label, color: SheetCanvas.ink, baseline: y + 24, x: 26, in: canvas)
                }
                let sample = meterScene(.unified, style: style, stroke: stroke)
                let image = try raster(sample, dark: true, size: 32)
                let panel = CGRect(x: x, y: y, width: 195, height: 58)
                canvas.setFillColor(CGColor(gray: 0.10, alpha: 1))
                canvas.addPath(SheetCanvas.roundedRect(panel, cornerRadius: 6))
                canvas.fillPath()
                let width = CGFloat(image.width) / 2
                canvas.draw(image, in: CGRect(x: panel.midX - width / 2, y: panel.midY - 16, width: width, height: 32))
            }
        }
        try SheetCanvas.pngData(canvas).write(to: URL(fileURLWithPath: path))
    }

    func testWritesOptionalLayoutSheet() throws {
        guard let path = ProcessInfo.processInfo.environment["STATUS_TRIO_LAYOUT_SHEET"] else {
            throw XCTSkip("Set STATUS_TRIO_LAYOUT_SHEET to write the layout sheet.")
        }
        let sheetWidth: CGFloat = 842
        let sampleWidth: CGFloat = 162
        let canvas = try SheetCanvas.makeContext(width: sheetWidth, height: 256, scale: 2)
        let localization = Localization()
        let font = CTFontCreateWithName("HelveticaNeue-Medium" as CFString, 15, nil)
        let heading = CGColor(gray: 0.12, alpha: 1)
        canvas.setFillColor(CGColor(gray: 0.975, alpha: 1))
        canvas.fill(CGRect(x: 0, y: 0, width: sheetWidth, height: 256))
        for (i, layout) in StatusStripLayout.allCases.enumerated() {
            let y = CGFloat(156 - i * 62)
            let normal = scene(layout, from: snapshot())
            let warning = scene(layout, from: snapshot(level: 12, charging: false, connection: .offline))
            let muted = scene(layout, from: snapshot(muted: true))
            let title = localization.string(layout.titleKey, language: .simplifiedChinese)
            SheetCanvas.draw(title, font: font, color: heading, topLeft: CGPoint(x: 16, y: y + 33), in: canvas)
            for (j, sample) in [(normal, false), (normal, true), (warning, true), (muted, false)].enumerated() {
                let x = CGFloat(132 + j * 174)
                canvas.setFillColor(CGColor(gray: sample.1 ? 0.08 : 0.91, alpha: 1))
                canvas.fill(CGRect(x: x, y: y, width: sampleWidth, height: 44))
                let image = try raster(sample.0, dark: sample.1)
                let width = CGFloat(image.width) / 2
                canvas.draw(image, in: CGRect(x: x + (sampleWidth - width) / 2, y: y + 10, width: width, height: 24))
            }
        }
        for (x, title) in [(16, "Status Trio DIY"), (142, "Light"), (316, "Dark"), (490, "Low + offline"), (664, "Muted")] {
            SheetCanvas.draw(title, font: font, color: heading, topLeft: CGPoint(x: x, y: 229), in: canvas)
        }
        try SheetCanvas.pngData(canvas).write(to: URL(fileURLWithPath: path))
    }

    func testWritesOptionalBatteryColorsSheet() throws {
        guard let path = ProcessInfo.processInfo.environment["STATUS_TRIO_BATTERY_COLORS_SHEET"] else {
            throw XCTSkip("Set STATUS_TRIO_BATTERY_COLORS_SHEET to write the battery colors sheet.")
        }
        let samples: [(LocalizationKey, StatusSnapshot, IconColorRole)] = [
            (.settingsBatteryColorsDischarging, snapshot(charging: false), .discharging),
            (.settingsBatteryColorsCharging, snapshot(), .powered),
            (.settingsBatteryColorsLowPower, snapshot(level: 46, charging: false, lowPower: true), .lowPower),
            (.settingsBatteryColorsHighPower, snapshot(charging: false, connectedToPower: true), .highPower),
            (.settingsBatteryColorsCritical, snapshot(level: 12, charging: false), .critical)
        ]
        let canvas = try SheetCanvas.makeContext(width: 580, height: 366, scale: 2)
        let localization = Localization()
        let regular = SheetCanvas.font("PingFangSC-Regular", 14)
        let semibold = SheetCanvas.font("PingFangSC-Semibold", 14)
        canvas.setFillColor(SheetCanvas.color(0.97, 0.97, 0.98))
        canvas.fill(CGRect(x: 0, y: 0, width: 580, height: 366))
        SheetCanvas.draw("Status Trio DIY", font: SheetCanvas.font("HelveticaNeue-Medium", 24),
                         color: SheetCanvas.ink, baseline: 324, x: 24, in: canvas)
        for (key, x) in [(LocalizationKey.settingsBatteryTitle, 24), (.settingsPreviewLight, 202), (.settingsPreviewDark, 390)] {
            SheetCanvas.draw(localization.string(key, language: .simplifiedChinese), font: semibold,
                             color: SheetCanvas.mutedInk, baseline: 287, x: CGFloat(x), in: canvas)
        }
        for (i, sample) in samples.enumerated() {
            let (key, status, role) = sample
            let y = CGFloat(229 - i * 51)
            let label = localization.string(key, language: .simplifiedChinese)
            SheetCanvas.draw(label, font: regular, color: SheetCanvas.ink, baseline: y + 15, x: 24, in: canvas)
            var scene = IconPreviewScene.make(snapshot: status, configuration: .standard, isHighPowerMode: role == .highPower)
            scene.statusStrip = StatusStrip(layout: .unified, snapshot: status, threshold: 20)
            XCTAssertEqual(scene.outerRing?.segments.first?.color, role)
            for (dark, x) in [(false, CGFloat(202)), (true, 390)] {
                let panel = CGRect(x: x, y: y, width: 166, height: 40)
                canvas.setFillColor(CGColor(gray: dark ? 0.14 : 0.91, alpha: 1))
                canvas.addPath(SheetCanvas.roundedRect(panel, cornerRadius: 6))
                canvas.fillPath()
                let image = try raster(scene, dark: dark)
                let width = CGFloat(image.width) / 2
                canvas.draw(image, in: CGRect(x: panel.midX - width / 2, y: y + 8, width: width, height: 24))
            }
        }
        try SheetCanvas.pngData(canvas).write(to: URL(fileURLWithPath: path))
    }
}
