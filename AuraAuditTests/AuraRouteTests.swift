import XCTest
@testable import AuraAudit

final class AuraRouteTests: XCTestCase {
    func testLoadingRouteCarriesTheSelectedPhoto() {
        let photo = AuraPhoto(data: Data([0xFF, 0xD8, 0xFF]), source: .photoLibrary)
        let route = AuraRoute.loading(photo)

        guard case .loading(let routedPhoto) = route else {
            return XCTFail("Expected a loading route")
        }

        XCTAssertEqual(routedPhoto, photo)
    }
}
