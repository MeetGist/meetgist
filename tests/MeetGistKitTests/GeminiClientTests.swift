// SPDX-License-Identifier: AGPL-3.0-only
import XCTest
@testable import MeetGistKit

final class GeminiClientTests: XCTestCase {
    func testGenerationAllowsLongResponses() async throws {
        XCTAssertTrue(URLProtocol.registerClass(GenerationStub.self))
        defer { URLProtocol.unregisterClass(GenerationStub.self) }

        let http = GeminiHTTP(apiKey: "test", base: "https://gemini.invalid")
        let result = try await http.generate(model: "test", parts: [["text": "test"]])
        XCTAssertEqual(result, "ok")
    }
}

private final class GenerationStub: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host == "gemini.invalid"
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        XCTAssertEqual(request.timeoutInterval, 600)
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(#"{"candidates":[{"content":{"parts":[{"text":"ok"}]}}]}"#.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
