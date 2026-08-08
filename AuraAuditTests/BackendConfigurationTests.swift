import XCTest
@testable import AuraAudit

final class BackendConfigurationTests: XCTestCase {
    func testFromInfoDictionaryTrimsTrailingSlash() {
        let configuration = BackendConfiguration.fromInfoDictionary([
            "AURA_BACKEND_BASE_URL": "https://aura-audit.example.workers.dev/"
        ])

        XCTAssertEqual(configuration.baseURL?.absoluteString, "https://aura-audit.example.workers.dev")
        XCTAssertTrue(configuration.isConfigured)
    }

    func testFromInfoDictionaryTreatsEmptyURLAsUnconfigured() {
        let configuration = BackendConfiguration.fromInfoDictionary([
            "AURA_BACKEND_BASE_URL": "   "
        ])

        XCTAssertNil(configuration.baseURL)
        XCTAssertFalse(configuration.isConfigured)
    }
}
