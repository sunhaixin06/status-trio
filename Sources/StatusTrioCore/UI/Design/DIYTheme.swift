import AppKit
import SwiftUI

// MARK: - Metrics

/// The single spacing/geometry ladder for every DIY surface.
///
/// The panel and the Settings window used to carry their own padding numbers, so
/// the same visual rhythm was re-derived per file and drifted. Everything here
/// sits on a 2 pt grid: `xxs`…`xl` for local spacing, `page` for the outer
/// margin. Values are `CGFloat` and `nonisolated` so tests and preview builders
/// can read them without a main-actor hop.
enum DIYMetrics {
    /// The narrowest gap the eye can read as separation at 1×/2×.
    static let hairline: CGFloat = 1
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 6
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 20
    /// Outer page margin for both the panel and the Settings pages.
    static let page: CGFloat = 24

    /// The status panel's fixed width. The window placement maths, the layout
    /// metrics and the preview cards all read this one value.
    static let panelWidth: CGFloat = 330
    static let panelInset: CGFloat = 12
    static let panelTopInset: CGFloat = 12
    static let panelBottomInset: CGFloat = 12

    /// Inner padding of a summary section card.
    static let cardPaddingH: CGFloat = 12
    static let cardPaddingV: CGFloat = 10
    /// Vertical gap between two section cards.
    static let cardGap: CGFloat = 10

    /// The minimum hit height of an interactive panel row. Apple's 24 pt is the
    /// floor; 26 keeps a comfortable target without inflating the scroll page.
    static let rowMinHeight: CGFloat = 26
    static let controlHeight: CGFloat = 22
}

// MARK: - Radii

/// Corner radii. Keys follow the component, not the number, so a restyle is one
/// edit instead of a search for scattered literals.
enum DIYRadius {
    /// A status chip or a tiny badge.
    static let chip: CGFloat = 6
    /// A small control: a segmented option, a stepper capsule.
    static let control: CGFloat = 8
    /// A settings row or a list tile inside a card.
    static let row: CGFloat = 10
    /// A summary card, a settings group, a panel card.
    static let card: CGFloat = 14
    /// The panel window itself (kept in sync with `AnchoredStatusPanel`).
    static let panel: CGFloat = 16
    /// A fully rounded capsule.
    static let pill: CGFloat = 999
}

// MARK: - Type

/// The typography ladder. Values are points, weights are roles: labels are
/// semibold and tracked, body copy is regular, every reading is monospaced so
/// digits do not jitter while a value ticks.
enum DIYType {
    static let sectionLabel = Font.system(size: 11, weight: .semibold)
    static let panelTitle = Font.system(size: 14, weight: .semibold)
    static let rowTitle = Font.system(size: 13, weight: .regular)
    static let rowSubtitle = Font.system(size: 11, weight: .regular)
    static let caption = Font.system(size: 10.5, weight: .medium)

    /// The title of a summary row inside the status panel. `bold` mirrors the
    /// user's "bold text in panel" switch instead of hard-coding a weight.
    static func rowTitle(bold: Bool) -> Font {
        .system(size: 13.5, weight: bold ? .semibold : .regular)
    }

    /// A measurement at the given optical size. Always monospaced digits.
    static func metric(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight).monospacedDigit()
    }
}

// MARK: - Palette

/// The palette is material-free on purpose: the panel already composites over
/// Liquid Glass / material / solid, and every card paints its own wash on top.
/// No token here introduces a blur, so a card stays a single cheap fill.
enum DIYPalette {
    /// The signal colour: the one accent this design uses for structure and
    /// emphasis. It is deliberately not `Color.accentColor` — the system accent
    /// belongs to controls, while the signal colour marks data and selection.
    static func signal(_ scheme: ColorScheme) -> Color {
        DIYColorTable.color(.signal, scheme: scheme)
    }

    /// A low-opacity version of the signal colour for selection washes.
    static func signalWash(_ scheme: ColorScheme, strength: Double = 1) -> Color {
        signal(scheme).opacity((scheme == .dark ? 0.16 : 0.12) * strength)
    }

    /// The fill of a card over the panel.
    static func cardFill(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.07)
            : Color.black.opacity(0.05)
    }

    /// A slightly stronger fill for the focused/expanded card.
    static func cardRaisedFill(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.10)
            : Color.black.opacity(0.065)
    }

    /// The hairline rim. `emphasized` is for hover and selection.
    static func cardStroke(_ scheme: ColorScheme, emphasized: Bool = false) -> Color {
        if emphasized {
            return scheme == .dark ? Color.white.opacity(0.22) : Color.black.opacity(0.16)
        }
        return scheme == .dark ? Color.white.opacity(0.10) : Color.black.opacity(0.08)
    }

    /// The 1 pt inner top edge that gives a card a machined bevel without a
    /// shadow pass.
    static func topSheen(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.10) : Color.white.opacity(0.55)
    }

    /// A separator that reads on every panel background.
    static func separator(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
    }

    /// Design-sheet constants: resolved in the Light scheme, for previews, tests
    /// and the static design sheet. Live UI reads `DIYColorToken` with the
    /// ambient colour scheme instead, so dark mode never borrows these values.
    static let positive = DIYColorTable.color(.success, scheme: .light)
    static let warning = DIYColorTable.color(.warning, scheme: .light)
    static let critical = DIYColorTable.color(.critical, scheme: .light)
}

// MARK: - Motion

/// One motion vocabulary. Durations stay under a quarter second so a click
/// feels instant; everything is cancellable and honors Reduce Motion.
enum DIYMotion {
    static let hover: Animation = .easeOut(duration: 0.16)
    static let toggle: Animation = .spring(response: 0.26, dampingFraction: 0.86)
    static let reveal: Animation = .easeOut(duration: 0.22)

    /// Returns `nil` when Reduce Motion is on, which makes the caller's
    /// `withAnimation` a plain state change instead of a motion that some users
    /// explicitly asked not to see.
    static func animation(_ base: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : base
    }
}

// MARK: - Card surface

/// Paints the standard card: a wash, a hairline rim and a 1 pt top bevel.
/// One fill + two strokes, no material and no shadow, so a scrolling panel with
/// a dozen cards still presents cheaply.
struct DIYCardBackground: ViewModifier {
    var radius: CGFloat
    var emphasized: Bool
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background(
                shape.fill(emphasized ? DIYPalette.cardRaisedFill(scheme) : DIYPalette.cardFill(scheme))
            )
            .overlay {
                shape.strokeBorder(
                    DIYPalette.cardStroke(scheme, emphasized: emphasized),
                    lineWidth: DIYMetrics.hairline
                )
            }
            .overlay(alignment: .top) {
                // A 1 pt inset sheen: enough to read as a raised edge, cheap
                // enough that it never shows up in a scroll profile.
                Rectangle()
                    .fill(DIYPalette.topSheen(scheme))
                    .frame(height: DIYMetrics.hairline)
                    .padding(.horizontal, radius)
                    .offset(y: DIYMetrics.hairline)
                    .allowsHitTesting(false)
            }
    }
}

extension View {
    /// Applies the standard DIY card surface.
    func diyCard(radius: CGFloat = DIYRadius.card, emphasized: Bool = false) -> some View {
        modifier(DIYCardBackground(radius: radius, emphasized: emphasized))
    }
}

// MARK: - Labels and values

/// The uppercase-ish tracked label above a group, a card header or a column.
/// Text is supplied already localized; the style never transforms the case
/// (that would break German nouns and CJK copy).
struct DIYSectionLabel: View {
    let text: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: DIYMetrics.xs) {
            Text(text)
                .font(DIYType.sectionLabel)
                .tracking(0.2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: DIYMetrics.xxs)
            if let trailing {
                Text(trailing)
                    .font(DIYType.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// A reading with its unit, rendered in one monospaced run so the unit never
/// shifts the number while the value updates.
struct DIYMetricValue: View {
    let value: String
    var unit: String? = nil
    var size: CGFloat = 13
    var weight: Font.Weight = .semibold
    var tint: Color? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            Text(value)
                .font(DIYType.metric(size, weight: weight))
            if let unit {
                Text(unit)
                    .font(DIYType.metric(max(9, size - 3), weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(tint ?? .primary)
        .accessibilityElement(children: .combine)
    }
}

/// A tiny state lamp used beside a card header.
struct DIYStatusDot: View {
    let color: Color
    var diameter: CGFloat = 6

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: diameter, height: diameter)
            .overlay(Circle().strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5))
            .accessibilityHidden(true)
    }
}

// MARK: - Hover

/// Adds a pointer highlight without a tracking area: `onHover` is a single
/// AppKit mouse-moved callback per view, and the fill is a plain colour change.
struct DIYHoverHighlight: ViewModifier {
    var radius: CGFloat
    var isEnabled: Bool = true
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovering = false

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(isHovering && isEnabled ? DIYPalette.signalWash(scheme, strength: 0.5) : .clear)
                    .allowsHitTesting(false)
            }
            .onHover { hovering in
                guard isEnabled else { return }
                withAnimation(DIYMotion.animation(DIYMotion.hover, reduceMotion: reduceMotion)) {
                    isHovering = hovering
                }
            }
    }
}

extension View {
    /// Highlights the row under the pointer.
    func diyHoverHighlight(radius: CGFloat = DIYRadius.row, isEnabled: Bool = true) -> some View {
        modifier(DIYHoverHighlight(radius: radius, isEnabled: isEnabled))
    }
}
