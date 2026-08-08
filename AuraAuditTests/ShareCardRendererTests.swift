import XCTest
@testable import AuraAudit

final class ShareCardRendererTests: XCTestCase {
    @MainActor
    func testRenderProducesVerticalStorySizedCard() {
        let renderer = ShareCardRenderer()
        let image = renderer.render(result: AuraAuditResult.fixture)

        XCTAssertEqual(image.size.width, 1080)
        XCTAssertEqual(image.size.height, 1920)
        XCTAssertEqual(image.scale, 1)
    }
}
