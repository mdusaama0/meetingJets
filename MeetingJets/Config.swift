import Foundation

enum GoogleConfig {
    static let clientID     = env["GOOGLE_CLIENT_ID"]     ?? ""
    static let clientSecret = env["GOOGLE_CLIENT_SECRET"] ?? ""

    // Registered in Google Cloud Console as an "installed app" OAuth client.
    // Any loopback port is allowed for installed apps — no GCP change needed.
    // Uses the literal 127.0.0.1 address (not "localhost") to match the
    // LocalCallbackServer's bind address exactly — "localhost" can resolve to
    // ::1 first on some networks, which nothing is listening on.
    static func redirectURI(port: UInt16) -> String { "http://127.0.0.1:\(port)/" }

    private static let env: [String: String] = {
        guard let url = Bundle.main.url(forResource: ".env", withExtension: nil),
              let contents = try? String(contentsOf: url, encoding: .utf8) else {
            assertionFailure("Missing .env in app bundle — add MeetingJets/.env and ensure it is listed under Copy Bundle Resources in Xcode.")
            return [:]
        }

        var result: [String: String] = [:]
        for line in contents.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { continue }
            let parts = trimmed.components(separatedBy: "=")
            guard parts.count >= 2 else { continue }
            let key   = parts[0].trimmingCharacters(in: .whitespaces)
            let value = parts.dropFirst().joined(separator: "=").trimmingCharacters(in: .whitespaces)
            result[key] = value
        }
        return result
    }()
}
