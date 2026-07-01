import Foundation
import AppKit
import Network

// MARK: - Errors

enum AuthError: Error, LocalizedError {
    case notAuthenticated
    case tokenExchangeFailed
    case refreshFailed
    case invalidURL
    case noPortAvailable
    case timeout

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:    return "Not signed in. Please sign in with Google."
        case .tokenExchangeFailed: return "Failed to complete sign-in."
        case .refreshFailed:       return "Session expired. Please sign in again."
        case .invalidURL:          return "Invalid URL."
        case .noPortAvailable:     return "Cannot open sign-in window. Try again."
        case .timeout:             return "Sign-in timed out. Please try again."
        }
    }
}

// MARK: - GoogleAuthService

class GoogleAuthService: ObservableObject, @unchecked Sendable {
    static let shared = GoogleAuthService()

    @Published var authState: AuthState = .unknown

    private var accessToken: String?
    private var tokenExpiry: Date?
    private var callbackServer: LocalCallbackServer?

    private init() {}

    // MARK: - App launch

    func checkInitialAuth() {
        Task { @MainActor in
            authState = .signingIn
            if let refreshToken = loadRefreshToken() {
                do {
                    try await refreshAccessToken(using: refreshToken)
                    let email = UserDefaults.standard.string(forKey: "googleUserEmail") ?? "Google Account"
                    authState = .signedIn(email: email)
                } catch {
                    clearAuthData()
                    authState = .signedOut
                }
            } else {
                authState = .signedOut
            }
        }
    }

    // MARK: - Sign in

    func signIn() async throws {
        // Don't touch authState here — keep it .signedOut so SignInView stays visible.
        // authState only becomes .signingIn during checkInitialAuth (token restore on launch).

        guard let port = LocalCallbackServer.findAvailablePort() else {
            throw AuthError.noPortAvailable
        }

        let redirectURI = GoogleConfig.redirectURI(port: port)

        var comps = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        comps.queryItems = [
            URLQueryItem(name: "client_id",     value: GoogleConfig.clientID),
            URLQueryItem(name: "redirect_uri",  value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope",         value: "https://www.googleapis.com/auth/calendar.readonly https://www.googleapis.com/auth/userinfo.email"),
            URLQueryItem(name: "access_type",   value: "offline"),
            URLQueryItem(name: "prompt",        value: "consent")
        ]

        guard let authURL = comps.url else { throw AuthError.invalidURL }

        let oauthState = UUID().uuidString
        var authComps = comps
        authComps.queryItems?.append(URLQueryItem(name: "state", value: oauthState))

        guard let authURLWithState = authComps.url else { throw AuthError.invalidURL }

        let server = LocalCallbackServer()
        callbackServer = server

        await MainActor.run { NSWorkspace.shared.open(authURLWithState) }

        let code = try await server.waitForCallback(on: port, expectedState: oauthState)
        callbackServer = nil

        try await exchangeCode(code, redirectURI: redirectURI)

        let email: String
        do { email = try await fetchUserEmail() }
        catch { email = "Google Account" }

        UserDefaults.standard.set(email, forKey: "googleUserEmail")
        await MainActor.run { authState = .signedIn(email: email) }
    }

    // MARK: - Cancel in-progress sign-in

    func cancelSignIn() {
        callbackServer?.cancel()
        callbackServer = nil
    }

    // MARK: - Sign out

    func signOut() {
        if let token = accessToken,
           let url = URL(string: "https://accounts.google.com/o/oauth2/revoke?token=\(token)") {
            URLSession.shared.dataTask(with: url).resume()
        }
        clearAuthData()
        Task { @MainActor in authState = .signedOut }
    }

    // MARK: - Token vending

    func validAccessToken() async throws -> String {
        if let token = accessToken, let expiry = tokenExpiry, expiry.timeIntervalSinceNow > 60 {
            return token
        }
        guard let refresh = loadRefreshToken() else {
            await MainActor.run { authState = .signedOut }
            throw AuthError.notAuthenticated
        }
        try await refreshAccessToken(using: refresh)
        guard let token = accessToken else { throw AuthError.notAuthenticated }
        return token
    }

    func forceRefreshToken() async throws -> String {
        guard let refresh = loadRefreshToken() else {
            await MainActor.run { authState = .signedOut }
            throw AuthError.notAuthenticated
        }
        try await refreshAccessToken(using: refresh)
        guard let token = accessToken else { throw AuthError.notAuthenticated }
        return token
    }

    // MARK: - Private network calls

    private func exchangeCode(_ code: String, redirectURI: String) async throws {
        let url = URL(string: "https://oauth2.googleapis.com/token")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 15

        let body = [
            "code=\(code.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? code)",
            "client_id=\(GoogleConfig.clientID)",
            "client_secret=\(GoogleConfig.clientSecret)",
            "redirect_uri=\(redirectURI.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? redirectURI)",
            "grant_type=authorization_code"
        ].joined(separator: "&")
        req.httpBody = body.data(using: .utf8)

        let (data, _) = try await URLSession.shared.data(for: req)
        let resp = try JSONDecoder().decode(TokenResponse.self, from: data)

        guard let at = resp.access_token else { throw AuthError.tokenExchangeFailed }
        accessToken = at
        tokenExpiry = Date().addingTimeInterval(TimeInterval(resp.expires_in ?? 3600))
        if let rt = resp.refresh_token { saveRefreshToken(rt) }
    }

    private func refreshAccessToken(using refreshToken: String) async throws {
        let url = URL(string: "https://oauth2.googleapis.com/token")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 15

        let body = [
            "refresh_token=\(refreshToken)",
            "client_id=\(GoogleConfig.clientID)",
            "client_secret=\(GoogleConfig.clientSecret)",
            "grant_type=refresh_token"
        ].joined(separator: "&")
        req.httpBody = body.data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: req)
        if let http = response as? HTTPURLResponse, http.statusCode == 400 || http.statusCode == 401 {
            clearAuthData()
            await MainActor.run { authState = .signedOut }
            throw AuthError.refreshFailed
        }

        let resp = try JSONDecoder().decode(TokenResponse.self, from: data)
        guard let at = resp.access_token else {
            clearAuthData()
            await MainActor.run { authState = .signedOut }
            throw AuthError.refreshFailed
        }
        accessToken = at
        tokenExpiry = Date().addingTimeInterval(TimeInterval(resp.expires_in ?? 3600))
        if let rt = resp.refresh_token { saveRefreshToken(rt) }
    }

    private func fetchUserEmail() async throws -> String {
        let url = URL(string: "https://www.googleapis.com/oauth2/v1/userinfo?alt=json")!
        guard let token = accessToken else { throw AuthError.notAuthenticated }
        var req = URLRequest(url: url)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 15
        let (data, _) = try await URLSession.shared.data(for: req)
        let info = try JSONDecoder().decode(UserInfoResponse.self, from: data)
        return info.email ?? "Google Account"
    }

    // MARK: - Keychain helpers

    private func saveRefreshToken(_ token: String) {
        if let data = token.data(using: .utf8) { KeychainHelper.save(key: "refreshToken", data: data) }
    }

    private func loadRefreshToken() -> String? {
        guard let data = KeychainHelper.load(key: "refreshToken") else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func clearAuthData() {
        accessToken = nil
        tokenExpiry = nil
        KeychainHelper.delete(key: "refreshToken")
        UserDefaults.standard.removeObject(forKey: "googleUserEmail")
    }
}

// MARK: - Codable helpers

private struct TokenResponse: Codable {
    let access_token: String?
    let refresh_token: String?
    let expires_in: Int?
    let token_type: String?
}

private struct UserInfoResponse: Codable {
    let email: String?
    let name: String?
}

// MARK: - Local callback HTTP server

class LocalCallbackServer {
    private var listener: NWListener?
    private var continuation: CheckedContinuation<String, Error>?
    private var resolved = false
    private var expectedState: String?

    static func findAvailablePort() -> UInt16? {
        for port in UInt16(52000)...UInt16(52100) {
            if canBind(port: port) { return port }
        }
        return nil
    }

    private static func canBind(port: UInt16) -> Bool {
        let sock = socket(AF_INET, SOCK_STREAM, 0)
        guard sock >= 0 else { return false }
        defer { Darwin.close(sock) }
        var reuse: Int32 = 1
        setsockopt(sock, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = port.bigEndian
        addr.sin_addr.s_addr = inet_addr("127.0.0.1")
        return withUnsafePointer(to: &addr) { ptr in
            ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.bind(sock, $0, socklen_t(MemoryLayout<sockaddr_in>.size)) == 0
            }
        }
    }

    func cancel() {
        guard !resolved else { return }
        resolved = true
        listener?.cancel()
        continuation?.resume(throwing: CancellationError())
    }

    func waitForCallback(on port: UInt16, expectedState: String) async throws -> String {
        self.expectedState = expectedState
        return try await withCheckedThrowingContinuation { cont in
            self.continuation = cont
            startListener(port: port)
            // 5-minute timeout
            Task {
                try? await Task.sleep(nanoseconds: 5 * 60 * 1_000_000_000)
                guard !self.resolved else { return }
                self.resolved = true
                self.listener?.cancel()
                cont.resume(throwing: AuthError.timeout)
            }
        }
    }

    private func startListener(port: UInt16) {
        let params = NWParameters.tcp
        params.allowLocalEndpointReuse = true
        guard let nwPort = NWEndpoint.Port(rawValue: port) else {
            continuation?.resume(throwing: AuthError.noPortAvailable)
            return
        }
        params.requiredLocalEndpoint = NWEndpoint.hostPort(host: "127.0.0.1", port: nwPort)
        guard let listener = try? NWListener(using: params, on: nwPort) else {
            continuation?.resume(throwing: AuthError.noPortAvailable)
            return
        }
        self.listener = listener

        listener.newConnectionHandler = { [weak self] conn in self?.handleConnection(conn) }
        listener.stateUpdateHandler = { [weak self] state in
            if case .failed(let err) = state, !(self?.resolved ?? true) {
                self?.resolved = true
                self?.continuation?.resume(throwing: err)
            }
        }
        listener.start(queue: .global(qos: .utility))
    }

    private func handleConnection(_ connection: NWConnection) {
        connection.start(queue: .global(qos: .utility))
        receiveData(connection: connection, accumulated: Data())
    }

    private func receiveData(connection: NWConnection, accumulated: Data) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] data, _, isComplete, _ in
            var buf = accumulated
            if let data = data { buf.append(data) }

            if let reqStr = String(data: buf, encoding: .utf8), reqStr.contains("\r\n\r\n") || isComplete {
                let requestLine = reqStr.components(separatedBy: "\r\n").first ?? ""
                let parts = requestLine.components(separatedBy: " ")
                if parts.count >= 2,
                   let comps = URLComponents(string: "http://localhost" + parts[1]) {

                    if comps.queryItems?.first(where: { $0.name == "error" }) != nil {
                        self?.fail(with: AuthError.tokenExchangeFailed)
                        return
                    }

                    let state = comps.queryItems?.first(where: { $0.name == "state" })?.value
                    guard state == self?.expectedState,
                          let code = comps.queryItems?.first(where: { $0.name == "code" })?.value else {
                        self?.fail(with: AuthError.tokenExchangeFailed)
                        return
                    }

                    let html = "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nConnection: close\r\n\r\n" +
                    "<html><head><meta charset='utf-8'><title>MeetingJets</title></head>" +
                    "<body style='font-family:-apple-system,sans-serif;text-align:center;padding:60px;background:#0a0a12;color:#4ECDC4'>" +
                    "<h2>✅ Signed in to MeetingJets!</h2><p style='color:#888'>You can close this tab.</p></body></html>"

                    connection.send(content: html.data(using: .utf8), completion: .contentProcessed({ _ in connection.cancel() }))
                    self?.listener?.cancel()

                    guard !(self?.resolved ?? true) else { return }
                    self?.resolved = true
                    self?.continuation?.resume(returning: code)
                    return
                }
            }
            if !isComplete { self?.receiveData(connection: connection, accumulated: buf) }
        }
    }

    private func fail(with error: Error) {
        guard !resolved else { return }
        resolved = true
        listener?.cancel()
        continuation?.resume(throwing: error)
    }
}
