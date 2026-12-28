import XCTest
@testable import Pale_In_Comparison

final class Pale_In_ComparisonTests: XCTestCase {
    func testLockExpires() {
        let now = Date()
        var config = PaleConfig()
        XCTAssertFalse(config.isLocked(at: now))
        config.lockUntil = now.addingTimeInterval(1)
        XCTAssertTrue(config.isLocked(at: now))
        XCTAssertFalse(config.isLocked(at: now.addingTimeInterval(1)))
    }

    func testOnlyReadableSettingsCanBeLocked() {
        XCTAssertTrue(PaleConfig(settings: PaleSettings(opacity: 0.8, grain: 0.2)).canLock)
        XCTAssertFalse(PaleConfig(settings: PaleSettings(opacity: 0.81)).canLock)
        XCTAssertFalse(PaleConfig(settings: PaleSettings(grain: 0.21)).canLock)
        XCTAssertFalse(PaleConfig(enabled: false).canLock)
    }

    func testConfigSurvivesSaving() throws {
        let config = PaleConfig(lockUntil: Date())
        let data = try JSONEncoder().encode(config)
        XCTAssertEqual(try JSONDecoder().decode(PaleConfig.self, from: data), config)
    }
}
