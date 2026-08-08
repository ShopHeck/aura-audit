import XCTest
@testable import AuraAudit

final class BackendModeProviderTests: XCTestCase {
    func testUnconfiguredProviderReturnsLocalFallbackModes() async {
        let provider = BackendModeProvider(client: UnconfiguredBackendClient())

        let snapshot = await provider.load()

        XCTAssertEqual(snapshot.source, .localFallback)
        XCTAssertEqual(snapshot.modes, AuditMode.localFallbacks)
        XCTAssertEqual(snapshot.status.kind, .mockFallback)
    }
}
