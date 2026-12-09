# Status Trio design system

This page describes the design system Status Trio ships. The token authority is
`Sources/StatusTrioCore/UI/Design/DIYTheme.swift`; the Settings chrome enums
(`SettingsMetrics`, `SettingsSidebarMetrics`) derive from it instead of carrying
their own literals. When a value changes in `DIYTheme.swift`, update this page
and regenerate the reference sheets in the same change.

![DIY design language, light](diy-theme-light.png)
![DIY design language, dark](diy-theme-dark.png)

The shipping panel and the DIY appearance page are captured from the real view
tree (an `NSHostingView` backing store; `ImageRenderer` cannot rasterize a
`ScrollView`):

| Light | Dark |
| --- | --- |
| ![Panel summary, light](diy-panel-summary-light.png) | ![Panel summary, dark](diy-panel-summary-dark.png) |
| ![Appearance page, light](diy-settings-appearance-light.png) | ![Appearance page, dark](diy-settings-appearance-dark.png) |
| ![Status strip states, light](diy-strip-light.png) | ![Status strip states, dark](diy-strip-dark.png) |

Regenerate the component sheets with
`DIY_WRITE_DESIGN_SHEET=1 swift test --filter DIYDesignSheetTests`, and the panel, appearance
and status-strip captures with
`DIY_WRITE_PANEL_SHEET=1 swift test --filter DIYPanelScreenshotTests`.

It adapts the upstream BAMA `mac-design`, `layout-grid`, and `design-system`
skills to this project. Read `.agents/rules/native-design.md` first; the project
architecture and these values override the upstream templates.

## Architecture

- The app is AppKit + SwiftUI. The Settings window is managed by the existing
  AppKit window controller; its content is SwiftUI.
- The Settings navigation is a custom folder sidebar with its own chrome: three
  collapsible folders (Icon & Menu Bar, System & Devices, Monitoring & Data)
  plus a fixed footer list (Status Panel, App Settings, About). App Icon keeps
  its four leaf pages. Do not replace it with a `Settings` scene, `TabView`, or
  `NavigationSplitView` unless an architecture change is explicitly requested.
- The menu bar and Dock share one icon scene source; see `.agents/rules/rendering.md`.
- Minimum deployment target is macOS 13. macOS 26 appearance APIs are isolated
  with availability checks; a newer compile SDK does not raise the floor.

## What is a token here

One token layer, `DIYTheme.swift`, and feature-specific metrics that derive from
it. BAMA's template tokens are still not copied in: the values here are tuned
for this product, not inherited.

| Kind | Authority |
| --- | --- |
| Spacing ladder, page margins, panel geometry | `DIYMetrics` |
| Corner radii | `DIYRadius` |
| Type roles | `DIYType` |
| Signal/accent, card fill and rim, status colours | `DIYPalette` |
| Motion durations and Reduce-Motion gate | `DIYMotion` |
| Card surface, section label, metric value, status dot, hover | `DIYCardBackground` (`.diyCard()`), `DIYSectionLabel`, `DIYMetricValue`, `DIYStatusDot`, `DIYHoverHighlight` |
| Settings spacing, card, row, icon, picker sizes | `SettingsMetrics` (values derived from `DIYMetrics` / `DIYRadius` / `DIYType`) |
| Sidebar spacing, row heights, tile, type sizes, motion | `SettingsSidebarMetrics` (same derivation) |
| Surfaces | `.diyCard()` for panel summary cards and Settings groups; `SettingsGroup` card; `SidebarMaterial`; system colors |
| Accent | The **signal** colour (`DIYPalette.signal`) for structure, selection and data emphasis; the system accent stays on controls (`Toggle`, `Picker`, system buttons) and on `SettingsIcon(tint:)`; feature colours (battery, arc) remain product semantics |

## Layout and spacing

From `SettingsMetrics`:

| Token | Value | Use |
| --- | --- | --- |
| `pageMargin` | 24 | Outer leading/trailing/bottom margin of a settings page |
| `pageTopMargin` | 20 | Top margin, owned by the pinned menu bar preview when present |
| `groupSpacing` | 20 | Vertical gap between card groups |
| `cardCorner` | `DIYRadius.card - 2` (12) | Settings card corner radius (continuous); panel cards use the full 14 |
| `rowPaddingH` | 14 | Row horizontal padding |
| `rowPaddingV` | 9 | Row vertical padding (denser page, same 4 pt grid) |
| `iconSize` | 26 | Row icon tile side |
| `iconCorner` | 6.5 | Icon tile corner for the default 26 pt tile; `SettingsIcon` derives `size * 0.25` |
| `dividerInset` | 52 | Divider start: `rowPaddingH + iconSize + 12` |
| `selectionRingInset` | 5 | Selection ring outside a card edge |
| `menuPickerWidth` | 160 | Shared pop-up menu width in Settings |
| `compactMenuPickerWidth` | 96 | Data-collection cadence table only; two pickers share one card |
| `visualChoiceCardWidth` / `Height` | 82 / 42 | Horizontal picture-card picker |
| `visualChoiceSpacing` | 8 | Gap between visual-choice cards |
| `appIconPictureOptionPreviewSize` | 64 × 42 | App-icon picture option preview |
| `appIconPictureOptionSpacing` | 6 | Gap for app-icon picture options |

Group internals: `SettingsGroup` uses a `DIYSectionLabel` (11 pt semibold,
0.2 tracking, secondary) with a 6 pt title-to-card gap, a
`controlBackgroundColor` card at the shared 12 pt radius, a 0.08-opacity primary
hairline, a 1 pt top bevel, and an 11 pt tertiary footnote. `SettingsHintRow` uses 11 pt
secondary text with an 11 pt `info.circle`, 6 pt spacing, `rowPaddingH`
horizontal and 8 pt vertical padding.

The 4 pt scale from `layout-grid` is the design basis for new layouts. The
existing values above are screenshot-tuned and stay as documented exceptions:
do not mechanically rewrite them to multiples of 4, and do not duplicate them
as literals when a shared metric exists.

The data-collection hardware table is the one deliberate compact-control
exception: it uses `compactMenuPickerWidth` and splits into two side-by-side
cards only when the content column can give each card 800 pt. The table is a
page-specific view; ordinary settings rows keep `menuPickerWidth`.

## Sidebar

From `SettingsSidebarMetrics`:

- `topInset` 42 (below traffic lights), `horizontalPadding` 10,
  `rowHorizontalPadding` 8, `subtopicRowHorizontalPadding` 6.
- `categoryRowHeight` 32 minimum (one folder row; long localized folder names
  wrap to two lines), `subtopicRowHeight` 26 (one page row),
  `categoryGroupSpacing` 4 between folders, `pinnedGroupVerticalPadding` 6 and
  `groupSeparatorInset` 18 around the fixed footer list.
- `tileSize` 22, `iconSlotWidth` 18, `iconPointSize` 16, `iconTextSpacing` 10,
  `runeFrame` 26, `runeStroke` 1.8.
- Type: category 13, subtopic 12, About version 10, chevron 10.
- `subtopicIndent` 34; `subtopicCornerRadius` / `categoryCornerRadius` =
  `DIYRadius.control` (8).
- Motion: `expandAnimationDuration` 0.17; selected-row signal opacity 0.22.

Page text lines up with the folder text (not its tile): outer padding +
indent + page row padding = folder text x. Keep that alignment when touching
the sidebar. Folder expansion is window-only state, and every scrolling folder
opens by default. The panel/app pages stay
pinned below a hairline as a fixed list of coloured-tile rows, so Settings and
About never scroll away and cannot be collapsed.

## Typography

The Settings chrome uses one small type ladder. Do not add a new size without a
reason; prefer these:

| Role | Size / weight | Color |
| --- | --- | --- |
| Group title | `DIYType.sectionLabel` — 11 semibold, 0.2 tracking | `.secondary` |
| Row title | 13 regular (`DIYType.rowTitle`) | primary |
| Panel row title | `DIYType.rowTitle(bold:)` — 13.5, weight follows the panel bold switch | primary |
| Panel metric | `DIYType.metric(_:weight:)` — monospaced digits | primary, or the status colour |
| Row description / status | 11 regular | `.secondary` (status may carry its own color) |
| Card footnote | 11 regular | `.tertiary` |
| Hint row | 11 regular | `.secondary` |
| Sidebar category | 13 | per selection state |
| Sidebar subtopic | 12 | per selection state |
| About version | 10 | `.secondary` |

Every reading uses `DIYType.metric`, which is monospaced-digit by construction: a
value that ticks must never shift the unit beside it. Body copy keeps the
proportional system face.

## Color and materials

- Prefer system semantic colors and materials first: `.primary`, `.secondary`,
  `.tertiary`, `.accentColor`, `Color(nsColor: .windowBackgroundColor)`,
  `.controlBackgroundColor`, and `SidebarMaterial` (`.sidebar`, behind-window).
- Custom color only where the system has no semantic equivalent. It must remain
  legible in Light and Dark and under Increase Contrast.
- Liquid Glass belongs to navigation, toolbars, popovers, and control layers.
  Do not add glass, extra backgrounds, strokes, or nested containers to content
  rows, settings cards, or data content.
- Status colors (battery, Bluetooth, network, memory, etc.) are product
  semantics and keep their existing definitions; the generic card chrome does
  not gain per-status tinting.
- Approved exception: the menu-bar instance editor's row-style and spacing
  rows use per-function icon tints (indigo, orange, teal, purple, blue, cyan,
  green, brown, pink) so the long editor is scannable by color. This is limited
  to that editor; new generic settings rows still use `.accentColor`.

## States

| State | Treatment |
| --- | --- |
| Hover | `.diyHoverHighlight()` only where interaction is otherwise invisible (footer actions, preview rows); filled cards and content rows do not animate on hover |
| Selected | Signal fill at `activeSelectionOpacity` (0.22) in the key window; sidebar rows keep their ring/fill |
| On / off state | A powered-on radio, VPN or service glyph uses the signal colour; the system accent stays on `Toggle`/`Picker`/system buttons |
| Disabled | System `.disabled`; keep contrast, do not gray out explanatory text that is still needed |
| Focus | System focus ring; do not draw a custom one on top of AppKit/SwiftUI controls |
| Warning / error | Text plus symbol or color already used by the feature; never color alone |

## Status panel

The summary is a divider list, one row group per section, inside one 330 pt
page. A card-per-section experiment was built and reverted: with eight sections
the cards read as a grid of tiles and cost more vertical space than the list they
replaced. Keep the list.

| Element | Rule |
| --- | --- |
| Width | `DIYMetrics.panelWidth` (330); the window placement maths reads the same value |
| Page inset | `panelInset` 12 horizontally, `panelTopInset` 12 above the first section |
| Section separation | `Divider()` between sections, 12 pt between rows |
| Footer | Pinned command bar: settings action, version, overflow menu, one hairline above it |
| Detail pages | Keep their existing card surfaces (`panelCardSurface`, hardware-monitor surface). Do not re-tint them; metric colour belongs to the ring and the value, not the card |

## Menu bar status strip

The strip is the DIY identity: a 24 pt-tall drawing that the status item renders
for every layout. Geometry and type rules:

| Rule | Value |
| --- | --- |
| Canvas | 24 pt tall; widths 106 (compact row) / 112 (three cells) / 148 (dual link capsules) |
| One centre line | Every reading and glyph is centred at y = 12; nothing rides a baseline |
| Battery reading | Always visible, `76%` with the percent sign at 68 % of the digit size, rounded monospaced digits. HarmonyOS adds a 13 × 6.5 pt battery mark in front of it; HyperOS keeps the number alone |
| No progress track | The menu bar does **not** draw a battery track under the number: at this height it read as a text underline. The Dock keeps its track |
| State glyph | Placed after the measured reading width (never a fixed offset), 5.5 pt clear of it |
| Glyphs | 14 pt network/volume symbols, monochrome template where the scene allows it |
| Styles | HarmonyOS (default): rounded card, medium digits, blue accent. HyperOS: solid capsule, bold rounded digits, orange accent. Inline carries no container in either style |
| Capsules | 21 pt tall, radius 7.5 (HyperOS) or 8 (HarmonyOS card); fill 0.095 (light) / 0.15 (dark) for capsules, 0.06 / 0.12 for cards; 0.5 pt hairline on HarmonyOS cards |
| Link capsule | Sized from its content: 15 pt glyph lane + 3 pt gap + band label + 8 pt padding |
| Level meter | The bottom indicator sits 3 pt after its glyph; the strip never draws a second meter |

State colours stay semantic: charging green, low battery critical red with a
warning triangle, muted slash, offline slash in critical red.

## Motion and smoothness

| Interaction | Token |
| --- | --- |
| Pointer hover on an affordance | `DIYMotion.hover` — 0.16 s ease-out fill change |
| Expand/collapse inside the panel | `DIYMotion.toggle` — 0.26 s spring, damping 0.86 |
| Route change / reveal | `DIYMotion.reveal` — 0.22 s ease-out |
| Reduce Motion on | `DIYMotion.animation(_:reduceMotion:)` returns `nil`, so the state change happens without motion |

Rules: no animation runs while nothing is on screen (no idle timers), no
continuous animation for decoration, and every animation is driven by a state
change the user caused or a value the user is watching.

## Performance budget

The visual language is chosen so a restyle cannot cost frames:

- Cards are one fill plus two hairlines. No material, no blur, no shadow pass
  inside a scrolling page; the panel's own glass/material is the only
  composite.
- Hover uses `onHover` (one AppKit callback per view) and a colour change, not a
  tracking area or a timeline.
- Section labels and metrics are single `Text` runs; readings are monospaced by
  font choice, not by measuring or re-laying out digits.
- The card stack draws the same view count as the previous separator list.

## System control or custom view

Use the system control when it already expresses the choice: `Toggle`,
`Picker`, `Menu`, `TextField`, `Button`, `LabeledContent`, `Form` in its Mac
form. Custom views are for product-specific rendering that the system cannot
express: the visual-choice picture cards, live previews, color wells,
hardware-monitor rings, and the menu bar simulation.

A new reusable chrome component (group, row, hint, metric set) needs a design
review and a documented reason. A page-specific view is fine.

## Change process

1. Read `.agents/rules/native-design.md`.
2. Reuse the existing components and metrics; change a shared value once, not
   per page.
3. Align through containers and a single leading edge per column; no ad-hoc
   `.offset` / `.position` or per-page magic numbers.
4. Isolate macOS 26+ APIs with availability checks; keep macOS 13 compiling.
5. Review the real rendering in Light and Dark, with long copy and supported
   window sizes, using the background UI testing flow and the installed
   `agent-desktop` provider.
6. Update this page if a documented value or rule changes.

## Upstream mapping

| Upstream | Status Trio use |
| --- | --- |
| `mac-design` | Read for HIG, native controls, hierarchy, menus, toolbars, Liquid Glass; project architecture overrides its Settings templates |
| `layout-grid` | Principles only (scale, margins, one leading edge, containers align); its `Grid.swift`, lint, probe, and overlay are not installed |
| `design-system` | Concept only; the tokens are `SettingsMetrics` / `SettingsSidebarMetrics`, and this page is the "which token when" reference |

Upstream template files (`Theme.swift`, `AppearanceSettings.swift`,
`Grid.swift`, snapshot tools) are not part of this project and must not be
copied in as-is.
