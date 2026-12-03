import XCTest
@testable import WhisperPolish

final class RecordingControllerTests: XCTestCase {
    private let now = Date(timeIntervalSinceReferenceDate: 1_000)

    // "Record on open" beat the keyboard's request in the same activation.
    func testKeyboardClaimsARecordingRecordOnOpenJustStarted() {
        XCTAssertTrue(RecordingController.keyboardMayClaim(
            launchRecordingStartedAt: now.addingTimeInterval(-1), now: now))
    }

    // An older recording holds speech from before the keyboard asked.
    func testKeyboardLeavesAnOlderLaunchRecordingAlone() {
        XCTAssertFalse(RecordingController.keyboardMayClaim(
            launchRecordingStartedAt: now.addingTimeInterval(-RecordingController.keyboardClaimWindow), now: now))
    }

    // A voice note the user started in the app is never typed into another app.
    func testKeyboardLeavesAnInAppRecordingAlone() {
        XCTAssertFalse(RecordingController.keyboardMayClaim(launchRecordingStartedAt: nil, now: now))
    }
}
