import SwiftUI

/// What the menu-bar slot for the main icon draws.
///
/// Three states only: the main icon (default), nothing, or one existing ring
/// standing in. The ring list is the same list the page shows; a ring chosen
/// here keeps its own row, its enabled switch and its position.
struct MainIconSlotGroup: View {
    @ObservedObject var store: SettingsStore
    @EnvironmentObject private var localization: Localization

    private enum Option: Hashable {
        case mainIcon
        case hidden
        case ring(UUID)
    }

    private var rings: [MenuBarInstance] {
        store.menuBarInstances.instances.filter { $0.content.isRing }
    }

    private var selection: Binding<Option> {
        Binding(
            get: {
                switch store.mainIconSlotChoice {
                case .mainIcon: return .mainIcon
                case .hidden: return .hidden
                case .ring(let id): return .ring(id)
                }
            },
            set: { option in
                switch option {
                case .mainIcon: store.setMainIconSlot(.mainIcon)
                case .hidden: store.setMainIconSlot(.hidden)
                case .ring(let id): store.setMainIconSlot(.ring(id))
                }
            }
        )
    }

    private func ringName(_ instance: MenuBarInstance) -> String {
        instance.name.isEmpty
            ? localization.string(.menuBarEditorUntitled)
            : instance.name
    }

    var body: some View {
        SettingsGroup {
            SettingsRow(
                "rectangle.dashed",
                tint: .gray,
                title: localization.string(.settingsAppIconMainSlotTitle),
                subtitle: localization.string(.settingsAppIconMainSlotDescription)
            ) {
                Picker("", selection: selection) {
                    Text(localization.string(.settingsAppIconMainIcon)).tag(Option.mainIcon)
                    Text(localization.string(.settingsAppIconMainSlotHidden)).tag(Option.hidden)
                    if !rings.isEmpty {
                        Divider()
                        ForEach(rings) { ring in
                            Text(ringName(ring)).tag(Option.ring(ring.id))
                        }
                    }
                }
                .labelsHidden()
                .settingsMenuPickerWidth()
                .accessibilityLabel(localization.string(.settingsAppIconMainSlotTitle))
            }
            .settingsRowAnchor("appIcon.mainSlot")
        }
    }
}
