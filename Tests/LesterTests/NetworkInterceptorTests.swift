import XCTest
@testable import Lester

final class NetworkInterceptorTests: XCTestCase {

    override func setUp() {
        super.setUp()
        NetworkInterceptor.isActive = true
        NetworkInterceptor.configuration = LesterConfiguration()
    }

    override func tearDown() {
        NetworkInterceptor.isActive = false
        NetworkInterceptor.configuration = LesterConfiguration()
        super.tearDown()
    }

    // MARK: - canInit

    func testCanInitWithHTTPS() {
        let request = URLRequest(url: URL(string: "https://example.com")!)
        XCTAssertTrue(NetworkInterceptor.canInit(with: request))
    }

    func testCanInitWithHTTP() {
        let request = URLRequest(url: URL(string: "http://example.com")!)
        XCTAssertTrue(NetworkInterceptor.canInit(with: request))
    }

    func testCannotInitWithNonHTTP() {
        let request = URLRequest(url: URL(string: "ftp://example.com")!)
        XCTAssertFalse(NetworkInterceptor.canInit(with: request))
    }

    func testCannotInitWhenInactive() {
        NetworkInterceptor.isActive = false
        let request = URLRequest(url: URL(string: "https://example.com")!)
        XCTAssertFalse(NetworkInterceptor.canInit(with: request))
    }

    func testSkipsAlreadyHandledRequests() {
        let url = URL(string: "https://example.com")!
        let mutableRequest = NSMutableURLRequest(url: url)
        URLProtocol.setProperty(true, forKey: NetworkInterceptor.handledKey, in: mutableRequest)
        XCTAssertFalse(NetworkInterceptor.canInit(with: mutableRequest as URLRequest))
    }

    // MARK: - Ignored URL Patterns

    func testIgnoredURLPatterns() {
        NetworkInterceptor.configuration = LesterConfiguration(
            ignoredURLPatterns: ["analytics.example.com", "tracking"]
        )

        let analyticsRequest = URLRequest(url: URL(string: "https://analytics.example.com/event")!)
        XCTAssertFalse(NetworkInterceptor.canInit(with: analyticsRequest))

        let trackingRequest = URLRequest(url: URL(string: "https://api.example.com/tracking/pixel")!)
        XCTAssertFalse(NetworkInterceptor.canInit(with: trackingRequest))

        let normalRequest = URLRequest(url: URL(string: "https://api.example.com/users")!)
        XCTAssertTrue(NetworkInterceptor.canInit(with: normalRequest))
    }

    func testIgnoredPatternsEmpty() {
        NetworkInterceptor.configuration = LesterConfiguration(ignoredURLPatterns: [])
        let request = URLRequest(url: URL(string: "https://analytics.example.com/event")!)
        XCTAssertTrue(NetworkInterceptor.canInit(with: request))
    }

    // MARK: - Canonical Request

    func testCanonicalRequest() {
        let request = URLRequest(url: URL(string: "https://example.com/test")!)
        let canonical = NetworkInterceptor.canonicalRequest(for: request)
        XCTAssertEqual(canonical.url, request.url)
    }
}
