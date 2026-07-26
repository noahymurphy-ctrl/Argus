import Foundation

enum NetError: LocalizedError {
    case badStatus(Int)
    case noData
    case message(String)
    var errorDescription: String? {
        switch self {
        case .badStatus(let c): return "Server returned status \(c)."
        case .noData:           return "No data returned."
        case .message(let m):   return m
        }
    }
}

enum Net {
    static let session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 15
        cfg.waitsForConnectivity = true
        cfg.httpAdditionalHeaders = ["User-Agent": "Argus-OSINT/1.0 (macOS; research tool)"]
        return URLSession(configuration: cfg)
    }()

    static func data(_ url: URL, headers: [String: String] = [:]) async throws -> Data {
        var req = URLRequest(url: url)
        for (k, v) in headers { req.setValue(v, forHTTPHeaderField: k) }
        let (data, resp) = try await session.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw NetError.badStatus(http.statusCode)
        }
        return data
    }

    static func json<T: Decodable>(_ type: T.Type, _ url: URL, headers: [String: String] = [:]) async throws -> T {
        let d = try await data(url, headers: headers)
        return try JSONDecoder().decode(T.self, from: d)
    }

    static func string(_ url: URL, headers: [String: String] = [:]) async throws -> String {
        let d = try await data(url, headers: headers)
        return String(decoding: d, as: UTF8.self)
    }
}
