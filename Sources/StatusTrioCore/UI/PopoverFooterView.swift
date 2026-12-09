import AppKit
import SwiftUI

/// The state-dependent parts of the popover footer, kept as plain data so the
/// settings label can be asserted without rendering a view.
enum PopoverFooterPresentation {
    /// Keep development identity in Settings About, not in the compact menu.
    static func settingsLabel(title: String, developmentSuffix _: String?) -> String {
        title
    }

    /// Opens the Menu Bar pane in System Settings. One extension serves the pane
    /// on every supported release (Control Center on macOS 13–25, Menu Bar from
    /// 26), so the ordered URL list needs no version branch. Kept as a small
    /// helper so the view and any future footer action share the same route.
    static func openMenuBarSettings(
        workspace: NSWorkspace = .shared,
        urls: [URL] = MenuBarHelpPolicy().systemSettingsURLs
    ) {
        for url in urls where workspace.open(url) {
            return
        }
    }
}

struct PopoverFooterView: View {
    @EnvironmentObject private var localization: Localization
    @ObservedObject private var updaterManager: UpdaterManager = .shared
    @Environment(\.colorScheme) private var scheme
    let openSettings: () -> Void
    let quit: () -> Void
    /// Closes the status panel before an action opens another window. The panel
    /// sits above normal windows, so About / updates / System Settings must not
    /// be left behind it.
    var dismissPanel: () -> Void = {}

    private var settingsTitle: String {
        PopoverFooterPresentation.settingsLabel(
            title: localization.string(.menuSettings),
            developmentSuffix: AppMetadata.developmentCodename
        )
    }

    var body: some View {
        HStack(alignment: .center, spacing: DIYMetrics.xs) {
            Button(action: openSettings) {
                HStack(spacing: DIYMetrics.xs) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(DIYPalette.signal(scheme).opacity(0.95))

                    Text(settingsTitle)
                        .font(DIYType.rowTitle)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    if let developmentCodename = AppMetadata.developmentCodename {
                        Text(developmentCodename)
                            .font(DIYType.caption)
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                            .layoutPriority(1)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, DIYMetrics.s)
                .frame(maxWidth: .infinity, minHeight: DIYMetrics.controlHeight, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(",", modifiers: .command)
            .accessibilityLabel(settingsTitle)
            .diyHoverHighlight(radius: DIYRadius.control)

            // The running build stays visible at the trailing edge: the footer
            // is where a test build is checked, and About is one more click.
            Text(AppMetadata.versionDisplayString)
                .font(DIYType.metric(10, weight: .medium))
                .foregroundStyle(.tertiary)
                .lineLimit(1)
                .fixedSize()

            Menu {
                Button(localization.string(.menuCheckForUpdates)) {
                    dismissPanel()
                    updaterManager.checkForUpdates(preference: .githubFirst)
                }
                // Sparkle reports `canCheckForUpdates == false` while a check
                // is in flight, which is exactly the disabled window the footer
                // wants; while idle it enables itself again.
                .disabled(!updaterManager.canCheckForUpdates)

                Button(localization.string(.menuCheckViaGitee)) {
                    dismissPanel()
                    updaterManager.checkForUpdates(preference: .giteeFirst)
                }
                .disabled(!updaterManager.canCheckForUpdates)

                Button(localization.format(.menuAbout, AppMetadata.name)) {
                    dismissPanel()
                    NSApplication.shared.orderFrontStandardAboutPanel(nil)
                }

                Button(localization.string(.menuOpenMenuBarSettings)) {
                    dismissPanel()
                    PopoverFooterPresentation.openMenuBarSettings()
                }

                Divider()

                Button(localization.string(.menuQuit), action: quit)
                    .keyboardShortcut("q", modifiers: .command)
            } label: {
                PanelActionGlyph(systemName: "ellipsis.circle")
                    .accessibilityLabel(localization.string(.menuMore))
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help(localization.string(.menuMore))
        }
        .diyHoverHighlight(radius: DIYRadius.control, isEnabled: false)
        .font(DIYType.rowTitle)
        .foregroundStyle(.secondary)
    }
}
