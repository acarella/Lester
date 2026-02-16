import Foundation

/// URLProtocol subclass that intercepts HTTP/HTTPS requests for inspection.
internal final class NetworkInterceptor: URLProtocol, @unchecked Sendable {
    static let handledKey = "com.lester.handled"

    private var dataTask: URLSessionDataTask?
    private var receivedData = Data()
    private var receivedResponse: URLResponse?
    private var record: RequestRecord?

    // MARK: - Configuration (set by Lester entry point)

    nonisolated(unsafe) static var configuration: LesterConfiguration = .init()
    nonisolated(unsafe) static var isActive: Bool = false

    // MARK: - URLProtocol

    override class func canInit(with request: URLRequest) -> Bool {
        guard isActive else { return false }

        // Only intercept HTTP/HTTPS
        guard let scheme = request.url?.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            return false
        }

        // Skip already-handled requests
        if URLProtocol.property(forKey: handledKey, in: request) != nil {
            return false
        }

        // Skip ignored URL patterns
        if let url = request.url?.absoluteString {
            for pattern in configuration.ignoredURLPatterns {
                if url.contains(pattern) {
                    return false
                }
            }
        }

        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    override func startLoading() {
        // Tag the request so we don't intercept it again
        let mutableRequest = (request as NSURLRequest).mutableCopy() as! NSMutableURLRequest
        URLProtocol.setProperty(true, forKey: NetworkInterceptor.handledKey, in: mutableRequest)

        let taggedRequest = mutableRequest as URLRequest

        // Create the record
        let requestHeaders = taggedRequest.allHTTPHeaderFields ?? [:]
        let requestBody = taggedRequest.httpBody

        let newRecord = RequestRecord(
            method: taggedRequest.httpMethod ?? "GET",
            url: taggedRequest.url ?? URL(string: "about:blank")!,
            requestHeaders: requestHeaders,
            requestBody: requestBody
        )
        self.record = newRecord

        // Add to store on the main actor
        let recordCopy = newRecord
        Task { @MainActor in
            RecordStore.shared.add(recordCopy)
        }

        // Create a session that does NOT use this protocol (avoid infinite loops)
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.protocolClasses = sessionConfig.protocolClasses?.filter { $0 != NetworkInterceptor.self }
        let session = URLSession(configuration: sessionConfig, delegate: self, delegateQueue: nil)

        let task = session.dataTask(with: taggedRequest)
        self.dataTask = task
        task.resume()
    }

    override func stopLoading() {
        dataTask?.cancel()
        dataTask = nil
    }
}

// MARK: - URLSessionDataDelegate

extension NetworkInterceptor: URLSessionDataDelegate {
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        receivedResponse = response
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        receivedData.append(data)
        client?.urlProtocol(self, didLoad: data)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error {
            record?.error = error.localizedDescription
            client?.urlProtocol(self, didFailWithError: error)
        } else {
            client?.urlProtocolDidFinishLoading(self)
        }

        // Update record with response data
        record?.completedAt = Date()
        if let httpResponse = receivedResponse as? HTTPURLResponse {
            record?.statusCode = httpResponse.statusCode
            var headers: [String: String] = [:]
            for (key, value) in httpResponse.allHeaderFields {
                headers["\(key)"] = "\(value)"
            }
            record?.responseHeaders = headers
        }
        record?.responseBody = receivedData.isEmpty ? nil : receivedData

        // Update store and optionally log
        if let updatedRecord = record {
            let shouldLog = NetworkInterceptor.configuration.consoleLoggingEnabled
            Task { @MainActor in
                RecordStore.shared.update(updatedRecord)
                if shouldLog {
                    ConsoleLogger.log(updatedRecord)
                }
            }
        }

        session.invalidateAndCancel()
    }
}
