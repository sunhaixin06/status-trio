import AppKit
import XCTest

@testable import StatusTrioCore

/// The menu-bar main slot: three states, one fallback rule, and a persistence
/// pair that must survive flipping through Hidden.
@MainActor
final class MainIconSlotTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!
    private var store: SettingsStore!

    override func setUp() async throws {
        suiteName = "StatusTrioCoreTests.MainIconSlot.\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        store = SettingsStore(defaults: defaults)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        store = nil
    }

    // MARK: - Fixtures

    private func ring(named name: String, enabled: Bool = false) -> MenuBarInstance {
        MenuBarInstance(name: name, isEnabled: enabled, content: .ring(.classic))
    }

    private func textInstance(named name: String) -> MenuBarInstance {
        MenuBarInstance(name: name, content: .lines(MenuBarLineContent(top: nil)))
    }

    // MARK: - Resolution

    func testDefaultsToTheMainIconWhenNothingWasEverChosen() {
        XCTAssertEqual(store.mainIconSlotMode, .mainIcon)
        XCTAssertNil(store.mainIconSlotRingID)
        XCTAssertEqual(store.mainIconSlotChoice, .mainIcon)
        XCTAssertEqual(store.resolvedMainIconSlot(), .mainIcon)
    }

    func testChoosingARingResolvesToItsFields() {
        let instance = ring(named: "圆环 1")
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [instance])

        store.setMainIconSlot(.ring(instance.id))

        XCTAssertEqual(store.mainIconSlotMode, .ring)
        XCTAssertEqual(store.mainIconSlotRingID, instance.id)
        XCTAssertEqual(store.resolvedMainIconSlot(), .ring(.classic))
    }

    /// A ring selected as the slot's stand-in keeps its own enabled switch; the
    /// slot does not require the ring to be drawing itself.
    func testDisabledRingCanStillStandIn() {
        let instance = ring(named: "圆环 2", enabled: false)
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [instance])

        store.setMainIconSlot(.ring(instance.id))

        XCTAssertEqual(store.resolvedMainIconSlot(), .ring(.classic))
        XCTAssertFalse(store.menuBarInstances.instances[0].isEnabled)
    }

    func testMissingRingFallsBackToTheMainIcon() {
        store.setMainIconSlot(.ring(UUID()))

        XCTAssertEqual(store.resolvedMainIconSlot(), .mainIcon)
    }

    func testRingThatBecameTextFallsBackToTheMainIcon() {
        var instance = ring(named: "圆环 1")
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [instance])
        store.setMainIconSlot(.ring(instance.id))

        instance.content = .lines(MenuBarLineContent(top: nil))
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [instance])

        XCTAssertEqual(store.resolvedMainIconSlot(), .mainIcon)
    }

    func testDeletingTheRingFallsBackToTheMainIcon() {
        let instance = ring(named: "圆环 1")
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [instance])
        store.setMainIconSlot(.ring(instance.id))

        store.menuBarInstances = .empty

        XCTAssertEqual(store.mainIconSlotMode, .ring, "The choice is kept for reappearing rings")
        XCTAssertEqual(store.resolvedMainIconSlot(), .mainIcon)
    }

    /// Hide is a deliberate choice, not a failed substitution, so it survives an
    /// empty ring list instead of reverting to the main icon.
    func testExplicitHideNeverFallsBack() {
        store.setMainIconSlot(.hidden)

        XCTAssertEqual(store.mainIconSlotMode, .hidden)
        XCTAssertEqual(store.resolvedMainIconSlot(), .hidden)
    }

    func testRestoringTheMainIconClearsNothingElse() {
        let a = ring(named: "圆环 1")
        let b = ring(named: "圆环 2")
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [a, b])
        store.setMainIconSlot(.ring(b.id))

        store.setMainIconSlot(.mainIcon)

        XCTAssertEqual(store.resolvedMainIconSlot(), .mainIcon)
        XCTAssertEqual(store.menuBarInstances.instances.map(\.id), [a.id, b.id])
        XCTAssertEqual(store.menuBarInstances.instances.map(\.isEnabled), [false, false])
    }

    // MARK: - Persistence

    func testChoiceSurvivesRelaunch() {
        let instance = ring(named: "圆环 1")
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [instance])
        store.setMainIconSlot(.ring(instance.id))

        let reopened = SettingsStore(defaults: defaults)

        XCTAssertEqual(reopened.mainIconSlotMode, .ring)
        XCTAssertEqual(reopened.mainIconSlotRingID, instance.id)
        XCTAssertEqual(reopened.resolvedMainIconSlot(), .ring(.classic))
    }

    func testHiddenKeepsTheRingForWhenTheModeReturns() {
        let instance = ring(named: "圆环 1")
        store.menuBarInstances = MenuBarInstancesConfiguration(instances: [instance])
        store.setMainIconSlot(.ring(instance.id))
        store.setMainIconSlot(.hidden)

        XCTAssertEqual(SettingsStore(defaults: defaults).mainIconSlotRingID, instance.id)

        store.setMainIconSlot(.ring(instance.id))
        XCTAssertEqual(store.resolvedMainIconSlot(), .ring(.classic))
    }

    func testUnknownStoredRingIDLoadsAsFallbackNotCrash() {
        defaults.set(MainIconSlotMode.ring.rawValue, forKey: SettingsStore.mainIconSlotModeDefaultsKey)
        defaults.set("not-a-uuid", forKey: SettingsStore.mainIconSlotRingIDDefaultsKey)

        let reopened = SettingsStore(defaults: defaults)

        XCTAssertEqual(reopened.mainIconSlotMode, .ring)
        XCTAssertNil(reopened.mainIconSlotRingID)
        XCTAssertEqual(reopened.resolvedMainIconSlot(), .mainIcon)
    }
}
