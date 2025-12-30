import XCTest
@testable import SmartActionsCore

final class SettingsStoreTests: XCTestCase {
    func testDefaultMMRLambdaInRange() {
        let lambda = SettingsStore.shared.mmrLambda
        XCTAssert(lambda >= 0.0 && lambda <= 1.0, "MMR lambda should be between 0.0 and 1.0")
    }
}
