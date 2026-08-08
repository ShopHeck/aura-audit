import XCTest
@testable import AuraAudit

final class RemoteAuraAuditServiceTests: XCTestCase {
    override func tearDown() {
        MockURLProtocol.handler = nil
        super.tearDown()
    }

    func testCreateAuditPostsImagePayloadAndMapsResult() async throws {
        let session = URLSession(configuration: .mocked)
        let client = CloudflareAuraBackendClient(
            configuration: BackendConfiguration(baseURL: URL(string: "https://worker.test")!),
            session: session
        )

        MockURLProtocol.handler = { request in
            XCTAssertEqual(request.url?.absoluteString, "https://worker.test/v1/audits")
            XCTAssertEqual(request.httpMethod, "POST")
            XCTAssertNil(request.value(forHTTPHeaderField: "X-Aura-App-Secret"))

            let body = try XCTUnwrap(request.httpBodyData)
            let payload = try JSONSerialization.jsonObject(with: body) as? [String: Any]
            XCTAssertEqual(payload?["installId"] as? String, "install-12345")
            XCTAssertEqual(payload?["mode"] as? String, "classic")
            XCTAssertEqual(payload?["imageMimeType"] as? String, "image/jpeg")
            XCTAssertEqual(payload?["imageBase64"] as? String, Data([0xFF, 0xD8, 0xFF, 0x00]).base64EncodedString())

            return (
                HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                """
                {
                  "auditId": "audit-123",
                  "result": {
                    "title": "Cosmic Side Quest Energy",
                    "subtitle": "A fictional read with highly specific snack-finding energy.",
                    "signals": [
                      "Finds the fun button in normal situations.",
                      "Has a suspiciously accurate playlist for errands.",
                      "Would be trusted with the group chat lore."
                    ],
                    "dailyQuest": "Give one boring task a dramatic title.",
                    "sharePrompt": "Post the card, not the selfie.",
                    "palette": [
                      { "red": 0.16, "green": 0.28, "blue": 0.86 },
                      { "red": 0.0, "green": 0.7, "blue": 0.64 },
                      { "red": 1.0, "green": 0.63, "blue": 0.22 }
                    ]
                  }
                }
                """.data(using: .utf8)!
            )
        }

        let request = BackendAuditRequest(
            installId: "install-12345",
            mode: "classic",
            imageData: Data([0xFF, 0xD8, 0xFF, 0x00])
        )
        let result = try await client.createAudit(request)

        XCTAssertEqual(result.title, "Cosmic Side Quest Energy")
        XCTAssertEqual(result.signals.count, 3)
        XCTAssertEqual(result.palette.count, 3)
    }

    func testFallbackAuraAuditServiceUsesFallbackWhenPrimaryFails() async throws {
        let service = FallbackAuraAuditService(
            primary: FailingAuditService(),
            fallback: FixedAuditService(result: .fixture)
        )

        let result = try await service.generateResult(for: AuraPhoto(data: Data([1, 2, 3]), source: .photoLibrary))

        XCTAssertEqual(result, .fixture)
    }
}

private extension URLRequest {
    var httpBodyData: Data? {
        if let httpBody {
            return httpBody
        }

        guard let httpBodyStream else {
            return nil
        }

        httpBodyStream.open()
        defer { httpBodyStream.close() }

        var data = Data()
        let bufferSize = 1_024
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }

        while httpBodyStream.hasBytesAvailable {
            let read = httpBodyStream.read(buffer, maxLength: bufferSize)
            if read <= 0 {
                break
            }
            data.append(buffer, count: read)
        }

        return data
    }
}

private struct FailingAuditService: AuraAuditGenerating {
    func generateResult(for photo: AuraPhoto) async throws -> AuraAuditResult {
        throw BackendClientError.notConfigured
    }
}

private struct FixedAuditService: AuraAuditGenerating {
    let result: AuraAuditResult

    func generateResult(for photo: AuraPhoto) async throws -> AuraAuditResult {
        result
    }
}
