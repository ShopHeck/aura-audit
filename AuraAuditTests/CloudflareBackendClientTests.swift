import XCTest
@testable import AuraAudit

final class CloudflareBackendClientTests: XCTestCase {
    override func tearDown() {
        MockURLProtocol.handler = nil
        super.tearDown()
    }

    func testModesFetchesModesFromCloudflareEndpoint() async throws {
        let session = URLSession(configuration: .mocked)
        let client = CloudflareAuraBackendClient(
            configuration: BackendConfiguration(baseURL: URL(string: "https://worker.test")!),
            session: session
        )

        MockURLProtocol.handler = { request in
            XCTAssertEqual(request.url?.absoluteString, "https://worker.test/v1/modes")
            return (
                HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!,
                """
                {
                  "modes": [
                    {
                      "id": "classic",
                      "name": "Classic Aura Audit",
                      "premium": false,
                      "description": "A fictional vibe report.",
                      "available": true
                    }
                  ]
                }
                """.data(using: .utf8)!
            )
        }

        let modes = try await client.modes()

        XCTAssertEqual(modes, [
            AuditMode(
                id: "classic",
                name: "Classic Aura Audit",
                isPremium: false,
                description: "A fictional vibe report.",
                isAvailable: true
            )
        ])
    }

    func testHealthReportsBackendEnvironment() async throws {
        let session = URLSession(configuration: .mocked)
        let client = CloudflareAuraBackendClient(
            configuration: BackendConfiguration(baseURL: URL(string: "https://worker.test")!),
            session: session
        )

        MockURLProtocol.handler = { request in
            XCTAssertEqual(request.url?.absoluteString, "https://worker.test/v1/health")
            return (
                HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                """
                {
                  "ok": true,
                  "environment": "development",
                  "services": {
                    "d1": true,
                    "kv": true,
                    "r2": true,
                    "aiGateway": true
                  }
                }
                """.data(using: .utf8)!
            )
        }

        let health = try await client.health()

        XCTAssertTrue(health.ok)
        XCTAssertEqual(health.environment, "development")
        XCTAssertTrue(health.services.d1)
        XCTAssertTrue(health.services.kv)
        XCTAssertTrue(health.services.r2)
        XCTAssertTrue(health.services.aiGateway)
    }

    func testUnconfiguredClientThrowsWithoutNetworkRequest() async {
        let client = CloudflareAuraBackendClient(
            configuration: BackendConfiguration(baseURL: nil),
            session: URLSession(configuration: .mocked)
        )

        do {
            _ = try await client.modes()
            XCTFail("Expected unconfigured client to throw")
        } catch let error as BackendClientError {
            XCTAssertEqual(error, .notConfigured)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
