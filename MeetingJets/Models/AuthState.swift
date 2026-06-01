import Foundation

enum AuthState: Equatable {
    case unknown
    case signedOut
    case signingIn
    case signedIn(email: String)
    case error(String)
}
