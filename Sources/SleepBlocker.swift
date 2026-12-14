import Foundation
import IOKit.pwr_mgt

/// 디스플레이 잠자기와 시스템 잠자기를 함께 막는다.
/// 화면이 잠기거나 디스플레이가 꺼져도 시스템은 깨어 있어 작업이 이어진다.
final class SleepBlocker: ObservableObject {
    @Published private(set) var isOn = false
    @Published private(set) var since = Date()
    private var assertionIDs: [IOPMAssertionID] = []

    private static let types = [
        kIOPMAssertionTypePreventUserIdleDisplaySleep,
        kIOPMAssertionTypePreventUserIdleSystemSleep,
    ]

    init() { turnOn() }

    func toggle() { isOn ? turnOff() : turnOn() }

    func turnOn() {
        guard !isOn else { return }
        for type in Self.types {
            var id: IOPMAssertionID = 0
            let result = IOPMAssertionCreateWithName(
                type as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Insom" as CFString,
                &id
            )
            if result == kIOReturnSuccess { assertionIDs.append(id) }
        }
        if !assertionIDs.isEmpty {
            isOn = true
            since = Date()
        }
    }

    func turnOff() {
        guard isOn else { return }
        assertionIDs.forEach { IOPMAssertionRelease($0) }
        assertionIDs.removeAll()
        isOn = false
    }

    deinit { turnOff() }
}
