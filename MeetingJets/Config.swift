import Foundation

enum GoogleConfig {
    static let clientID     = env["GOOGLE_CLIENT_ID"]     ?? ""
    static let clientSecret = env["GOOGLE_CLIENT_SECRET"] ?? ""

    // Registered in Google Cloud Console as an "installed app" OAuth client.
    // Any localhost port is allowed for installed apps — no GCP change needed.
    static func redirectURI(port: UInt16) -> String { "http://localhost:\(port)/" }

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
