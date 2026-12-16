import Foundation

/// What occupies the menu-bar slot that normally shows the main icon.
///
/// Three states, and only three: the main icon (default), nothing, or one of
/// the existing ring instances standing in for the main icon. The choice never
/// edits, reorders or removes the rings themselves — a ring used here keeps its
/// own row and its own enabled switch.
enum MainIconSlotChoice: Equatable, Sendable {
    case mainIcon
    case hidden
    case ring(UUID)
}

/// The persisted half of the choice: a mode plus the ring it points at.
///
/// Splitting the id out of the mode keeps a ring selection alive while the user
/// flips to Hidden and back, so returning to "ring" does not silently reset the
/// picker to the main icon.
enum MainIconSlotMode: String, CaseIterable, Sendable {
    case mainIcon
    case hidden
    case ring
}

/// The resolved content of the main slot for one render.
enum MainIconSlotContent: Equatable, Sendable {
    case mainIcon
    case hidden
    case ring(IconLayerFields)
}

/// Resolves the persisted choice against the live ring instances.
///
/// Fallback rules, in the order they apply:
/// 1. An explicit `hidden` is honoured even when no ring exists — hiding is a
///    deliberate choice, not a failed substitution.
/// 2. A selected ring that still exists and still carries ring fields is shown.
/// 3. Anything else (ring deleted, id cleared, instance turned into text) falls
///    back to the main icon.
enum MainIconSlotResolver {
    static func resolve(
        mode: MainIconSlotMode,
        ringID: UUID?,
        instances: [MenuBarInstance]
    ) -> MainIconSlotContent {
        switch mode {
        case .mainIcon:
            return .mainIcon
        case .hidden:
            return .hidden
        case .ring:
            guard let ringID,
                  let instance = instances.first(where: { $0.id == ringID }),
                  case let .ring(fields) = instance.content
            else { return .mainIcon }
            return .ring(fields)
        }
    }
}
