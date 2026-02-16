import XCTest
@testable import Lester

final class RequestRecordTests: XCTestCase {

    private func makeRecord(
        method: String = "GET",
        url: String = "https://api.example.com/users/123?page=1",
        statusCode: Int? = 200,
        requestBody: Data? = nil,
        responseBody: Data? = nil,
        error: String? = nil,
        duration: TimeInterval? = 0.5
    ) -> RequestRecord {
        let startedAt = Date()
        return RequestRecord(
            startedAt: startedAt,
            completedAt: duration.map { startedAt.addingTimeInterval($0) },
            method: method,
            url: URL(string: url)!,
            requestHeaders: ["Content-Type": "application/json"],
            requestBody: requestBody,
            statusCode: statusCode,
            responseHeaders: ["Content-Type": "application/json"],
            responseBody: responseBody,
            error: error
        )
    }

    // MARK: - Status Classification

    func testIsSuccess() {
        XCTAssertTrue(makeRecord(statusCode: 200).isSuccess)
        XCTAssertTrue(makeRecord(statusCode: 201).isSuccess)
        XCTAssertTrue(makeRecord(statusCode: 299).isSuccess)
        XCTAssertFalse(makeRecord(statusCode: 300).isSuccess)
        XCTAssertFalse(makeRecord(statusCode: 404).isSuccess)
        XCTAssertFalse(makeRecord(statusCode: nil).isSuccess)
    }

    func testIsClientError() {
        XCTAssertTrue(makeRecord(statusCode: 400).isClientError)
        XCTAssertTrue(makeRecord(statusCode: 404).isClientError)
        XCTAssertTrue(makeRecord(statusCode: 499).isClientError)
        XCTAssertFalse(makeRecord(statusCode: 200).isClientError)
        XCTAssertFalse(makeRecord(statusCode: 500).isClientError)
    }

    func testIsServerError() {
        XCTAssertTrue(makeRecord(statusCode: 500).isServerError)
        XCTAssertTrue(makeRecord(statusCode: 503).isServerError)
        XCTAssertTrue(makeRecord(statusCode: 599).isServerError)
        XCTAssertFalse(makeRecord(statusCode: 200).isServerError)
        XCTAssertFalse(makeRecord(statusCode: 400).isServerError)
    }

    // MARK: - Status Icon

    func testStatusIcon() {
        XCTAssertEqual(makeRecord(statusCode: 200).statusIcon, "✅")
        XCTAssertEqual(makeRecord(statusCode: 404).statusIcon, "⚠️")
        XCTAssertEqual(makeRecord(statusCode: 500).statusIcon, "❌")
        XCTAssertEqual(makeRecord(statusCode: nil, duration: nil).statusIcon, "⏳")
        XCTAssertEqual(makeRecord(statusCode: 200, error: "timeout").statusIcon, "❌")
    }

    // MARK: - URL Components

    func testHost() {
        let record = makeRecord(url: "https://api.example.com/users")
        XCTAssertEqual(record.host, "api.example.com")
    }

    func testPath() {
        let record = makeRecord(url: "https://api.example.com/users/123?page=1")
        XCTAssertEqual(record.path, "/users/123")
    }

    // MARK: - Duration

    func testDuration() {
        let record = makeRecord(duration: 0.5)
        XCTAssertEqual(record.durationMilliseconds, 500)
    }

    func testDurationNilWhenIncomplete() {
        let record = makeRecord(duration: nil)
        XCTAssertNil(record.duration)
        XCTAssertNil(record.durationMilliseconds)
    }

    // MARK: - Body Sizes

    func testBodySizes() {
        let body = Data("hello world".utf8)
        let record = makeRecord(requestBody: body, responseBody: body)
        XCTAssertEqual(record.requestBodySize, 11)
        XCTAssertEqual(record.responseBodySize, 11)
    }

    func testEmptyBodySizes() {
        let record = makeRecord()
        XCTAssertEqual(record.requestBodySize, 0)
        XCTAssertEqual(record.responseBodySize, 0)
    }

    // MARK: - Body Strings

    func testRequestBodyString() {
        let body = Data("{\"key\":\"value\"}".utf8)
        let record = makeRecord(requestBody: body)
        XCTAssertEqual(record.requestBodyString, "{\"key\":\"value\"}")
    }

    func testResponseBodyString() {
        let body = Data("response text".utf8)
        let record = makeRecord(responseBody: body)
        XCTAssertEqual(record.responseBodyString, "response text")
    }

    func testNilBodyString() {
        let record = makeRecord()
        XCTAssertNil(record.requestBodyString)
        XCTAssertNil(record.responseBodyString)
    }

    // MARK: - Pretty JSON

    func testPrettyPrintedResponseJSON() {
        let json = Data("{\"name\":\"test\",\"value\":42}".utf8)
        let record = makeRecord(responseBody: json)
        let pretty = record.prettyPrintedResponseJSON
        XCTAssertNotNil(pretty)
        XCTAssertTrue(pretty!.contains("\"name\""))
        XCTAssertTrue(pretty!.contains("\"value\""))
    }

    func testPrettyPrintedResponseJSONInvalid() {
        let notJSON = Data("not json".utf8)
        let record = makeRecord(responseBody: notJSON)
        XCTAssertNil(record.prettyPrintedResponseJSON)
    }

    // MARK: - Content Type

    func testResponseContentType() {
        let record = makeRecord()
        XCTAssertEqual(record.responseContentType, "application/json")
    }

    // MARK: - isComplete

    func testIsComplete() {
        XCTAssertTrue(makeRecord(duration: 0.5).isComplete)
        XCTAssertFalse(makeRecord(duration: nil).isComplete)
    }

    // MARK: - Format Bytes

    func testFormatBytes() {
        XCTAssertEqual(RequestRecord.formatBytes(0), "0 B")
        XCTAssertEqual(RequestRecord.formatBytes(512), "512 B")
        XCTAssertEqual(RequestRecord.formatBytes(1024), "1.0 KB")
        XCTAssertEqual(RequestRecord.formatBytes(1536), "1.5 KB")
        XCTAssertEqual(RequestRecord.formatBytes(1048576), "1.0 MB")
    }
}
