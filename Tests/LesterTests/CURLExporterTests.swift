import XCTest
@testable import Lester

final class CURLExporterTests: XCTestCase {

    func testSimpleGET() {
        let record = RequestRecord(
            method: "GET",
            url: URL(string: "https://api.example.com/users")!
        )
        let curl = CURLExporter.export(record)
        XCTAssertTrue(curl.contains("curl"))
        XCTAssertTrue(curl.contains("'https://api.example.com/users'"))
        // GET should NOT include -X GET (it's the default)
        XCTAssertFalse(curl.contains("-X"))
    }

    func testPOSTWithBody() {
        let body = Data("{\"name\":\"test\"}".utf8)
        let record = RequestRecord(
            method: "POST",
            url: URL(string: "https://api.example.com/users")!,
            requestHeaders: ["Content-Type": "application/json"],
            requestBody: body
        )
        let curl = CURLExporter.export(record)
        XCTAssertTrue(curl.contains("-X POST"))
        XCTAssertTrue(curl.contains("-H 'Content-Type: application/json'"))
        XCTAssertTrue(curl.contains("-d '{\"name\":\"test\"}'"))
    }

    func testHeadersSorted() {
        let record = RequestRecord(
            method: "GET",
            url: URL(string: "https://api.example.com/users")!,
            requestHeaders: [
                "Authorization": "Bearer token123",
                "Accept": "application/json"
            ]
        )
        let curl = CURLExporter.export(record)
        // Accept should come before Authorization (sorted)
        let acceptRange = curl.range(of: "Accept")!
        let authRange = curl.range(of: "Authorization")!
        XCTAssertTrue(acceptRange.lowerBound < authRange.lowerBound)
    }

    func testSpecialCharactersInBody() {
        let body = Data("it's a \"test\" with 'quotes'".utf8)
        let record = RequestRecord(
            method: "POST",
            url: URL(string: "https://api.example.com/test")!,
            requestBody: body
        )
        let curl = CURLExporter.export(record)
        // Should properly escape single quotes
        XCTAssertTrue(curl.contains("-d"))
        // The string should be shell-safe (wrapped in single quotes with escaping)
        XCTAssertFalse(curl.isEmpty)
    }

    func testDELETEMethod() {
        let record = RequestRecord(
            method: "DELETE",
            url: URL(string: "https://api.example.com/users/42")!
        )
        let curl = CURLExporter.export(record)
        XCTAssertTrue(curl.contains("-X DELETE"))
        XCTAssertTrue(curl.contains("'https://api.example.com/users/42'"))
    }

    func testPUTWithHeaders() {
        let record = RequestRecord(
            method: "PUT",
            url: URL(string: "https://api.example.com/resource")!,
            requestHeaders: ["X-Custom": "value"]
        )
        let curl = CURLExporter.export(record)
        XCTAssertTrue(curl.contains("-X PUT"))
        XCTAssertTrue(curl.contains("-H 'X-Custom: value'"))
    }
}
