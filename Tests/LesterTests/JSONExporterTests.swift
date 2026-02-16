import XCTest
@testable import Lester

final class JSONExporterTests: XCTestCase {

    func testExportProducesValidJSON() {
        let record = RequestRecord(
            method: "GET",
            url: URL(string: "https://api.example.com/data")!,
            requestHeaders: ["Accept": "application/json"],
            statusCode: 200,
            responseHeaders: ["Content-Type": "application/json"],
            responseBody: Data("{\"result\":true}".utf8)
        )

        let data = JSONExporter.export(record)
        XCTAssertNotNil(data)

        let json = try! JSONSerialization.jsonObject(with: data!) as! [String: Any]
        XCTAssertEqual(json["url"] as? String, "https://api.example.com/data")  // deserialized, no escaping
        XCTAssertEqual(json["method"] as? String, "GET")
        XCTAssertEqual(json["statusCode"] as? Int, 200)
        XCTAssertNotNil(json["timestamp"])
    }

    func testExportIncludesHeaders() {
        let record = RequestRecord(
            method: "POST",
            url: URL(string: "https://api.example.com/data")!,
            requestHeaders: ["Content-Type": "application/json", "Authorization": "Bearer xyz"],
            statusCode: 201,
            responseHeaders: ["X-Request-Id": "abc123"]
        )

        let data = JSONExporter.export(record)!
        let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]

        let reqHeaders = json["requestHeaders"] as! [String: String]
        XCTAssertEqual(reqHeaders["Content-Type"], "application/json")
        XCTAssertEqual(reqHeaders["Authorization"], "Bearer xyz")

        let resHeaders = json["responseHeaders"] as! [String: String]
        XCTAssertEqual(resHeaders["X-Request-Id"], "abc123")
    }

    func testExportIncludesTextBodies() {
        let requestBody = Data("{\"input\":\"value\"}".utf8)
        let responseBody = Data("{\"output\":\"result\"}".utf8)

        let record = RequestRecord(
            method: "POST",
            url: URL(string: "https://api.example.com/process")!,
            requestBody: requestBody,
            statusCode: 200,
            responseBody: responseBody
        )

        let data = JSONExporter.export(record)!
        let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]

        // Text bodies should be strings, not base64
        XCTAssertEqual(json["requestBody"] as? String, "{\"input\":\"value\"}")
        XCTAssertEqual(json["responseBody"] as? String, "{\"output\":\"result\"}")
    }

    func testExportIncludesDuration() {
        let start = Date()
        let record = RequestRecord(
            startedAt: start,
            completedAt: start.addingTimeInterval(1.234),
            method: "GET",
            url: URL(string: "https://api.example.com/slow")!,
            statusCode: 200
        )

        let data = JSONExporter.export(record)!
        let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]

        let duration = json["duration"] as! Double
        XCTAssertEqual(duration, 1.234, accuracy: 0.01)
    }

    func testExportIncludesError() {
        let record = RequestRecord(
            method: "GET",
            url: URL(string: "https://api.example.com/fail")!,
            error: "Connection timed out"
        )

        let data = JSONExporter.export(record)!
        let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]

        XCTAssertEqual(json["error"] as? String, "Connection timed out")
    }

    func testExportString() {
        let record = RequestRecord(
            method: "GET",
            url: URL(string: "https://api.example.com/test")!,
            statusCode: 200
        )

        let string = JSONExporter.exportString(record)
        XCTAssertNotNil(string)
        // JSONSerialization escapes forward slashes, so check for the escaped form
        XCTAssertTrue(string!.contains("api.example.com"))
        XCTAssertTrue(string!.contains("\"method\" : \"GET\""))
    }
}
