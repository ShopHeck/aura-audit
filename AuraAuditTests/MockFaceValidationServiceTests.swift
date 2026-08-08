import XCTest
@testable import AuraAudit

final class MockFaceValidationServiceTests: XCTestCase {
    func testValidateRejectsEmptyPhotoData() async throws {
        let service = MockFaceValidationService()
        let request = AuraPhoto(data: Data(), source: .photoLibrary)

        let result = try await service.validate(request)

        XCTAssertEqual(result.status, .noFaceDetected)
        XCTAssertFalse(result.isValid)
    }

    func testValidateAcceptsCameraPlaceholderForMilestoneOne() async throws {
        let service = MockFaceValidationService()
        let request = AuraPhoto(data: nil, source: .cameraPlaceholder)

        let result = try await service.validate(request)

        XCTAssertEqual(result.status, .valid)
        XCTAssertTrue(result.isValid)
    }
}
