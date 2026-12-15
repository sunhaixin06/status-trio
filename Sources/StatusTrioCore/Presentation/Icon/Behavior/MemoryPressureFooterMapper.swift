import Foundation

enum MemoryPressureFooterMapper {
    static func state(reading: MemoryPressureReading?, now: Date,
                      style: VolumeDisplayStyle, strokeScale: Double,
                      colors: HardwareRingColorConfiguration = .init()) -> FooterState {
        let fresh = reading.flatMap { $0.isFresh(at: now) ? $0 : nil }
        return state(level: fresh?.level ?? .unknown, percent: fresh?.percent,
                     style: style, strokeScale: strokeScale, colors: colors)
    }

    static func state(level: MemoryPressureLevel, percent: Int?, style: VolumeDisplayStyle,
                      strokeScale: Double, colors: HardwareRingColorConfiguration = .init()) -> FooterState {
        // Fill follows the measured percentage; color follows the system pressure level.
        let validPercent = level == .unknown ? nil : percent.flatMap { (0...100).contains($0) ? $0 : nil }
        let progress = Double(validPercent ?? 0) / 100
        let color: IconColorRole = if validPercent != nil, let resolved = color(for: level, colors: colors) {
            resolved.isPrimaryAdaptive ? .primary : .custom(resolved)
        } else {
            .inactive
        }
        let reading = validPercent.map { "\($0)%" }
        switch style {
        case .dots:
            return .dots(DotsState(count: 4, activeCount: Int((progress * 4).rounded()), color: color,
                                   strokeScale: strokeScale, metricReading: reading))
        case .arc, .verticalBar:
            return .arc(ArcState(progress: progress, color: color, strokeScale: strokeScale,
                                 isVertical: style == .verticalBar, metricReading: reading))
        }
    }

    static func color(for level: MemoryPressureLevel, colors: HardwareRingColorConfiguration = .init()) -> IconRGBA? {
        switch level {
        case .normal: colors.memoryPressureNormalColor
        case .warning: colors.memoryPressureWarningColor
        case .critical: colors.memoryPressureCriticalColor
        case .unknown: nil
        }
    }
}
