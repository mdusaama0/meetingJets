import SwiftUI

struct SignInView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var authService = GoogleAuthService.shared
    @ObservedObject private var settings    = AppSettings.shared

    @State private var isSigningIn = false
    @State private var errorMessage: String?

    var body: some View {
        let theme = themeManager.current
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                // App icon + title
                HStack(spacing: 8) {
                    Image(systemName: "airplane")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.accent)
                    Text("MEETINGJETS ATC")
                        .font(themeManager.font(named: theme.fontHeader, size: 14, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                }
                .padding(.top, 24)

                // Calendar icon
                ZStack {
                    Circle()
                        .fill(theme.accent.opacity(0.12))
                        .frame(width: 60, height: 60)
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 26))
                        .foregroundColor(theme.accent)
                }

                VStack(spacing: 6) {
                    Text("Connect Google Calendar")
                        .font(themeManager.font(named: theme.fontHeader, size: 14, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    Text("Sign in to see your meetings as jets")
                        .font(themeManager.font(named: theme.fontBody, size: 11))
                        .foregroundColor(theme.textMuted)
                        .multilineTextAlignment(.center)
                }

                // Google sign-in button
                Button(action: signIn) {
                    HStack(spacing: 8) {
                        if isSigningIn {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .scaleEffect(0.7)
                                .tint(.white)
                        } else {
                            Image(systemName: "person.badge.key.fill")
                                .font(.system(size: 13))
                        }
                        Text(isSigningIn ? "Opening browser…" : "Sign in with Google")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(isSigningIn ? Color(hex: "#4285F4").opacity(0.6) : Color(hex: "#4285F4"))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .disabled(isSigningIn)
                .padding(.horizontal, 20)

                // Cancel button while browser is open
                if isSigningIn {
                    Button("Cancel") {
                        GoogleAuthService.shared.cancelSignIn()
                        isSigningIn = false
                        errorMessage = nil
                    }
                    .font(.system(size: 11))
                    .foregroundColor(theme.textMuted)
                    .buttonStyle(.plain)
                }

                if let err = errorMessage {
                    Text(err)
                        .font(.system(size: 10))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }

                // Demo data option
                Button("Or try with demo data") {
                    settings.useDemoData = true
                }
                .font(.system(size: 10))
                .foregroundColor(theme.accent)
                .buttonStyle(.plain)

                Text("Read-only access · We never modify your calendar.")
                    .font(.system(size: 9))
                    .foregroundColor(theme.textMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity)
        }
        .background(theme.backgroundPrimary)
    }

    private func signIn() {
        isSigningIn = true
        errorMessage = nil
        Task {
            do {
                try await GoogleAuthService.shared.signIn()
                await MainActor.run { isSigningIn = false }
            } catch is CancellationError {
                await MainActor.run { isSigningIn = false }
            } catch {
                await MainActor.run {
                    isSigningIn = false
                    errorMessage = error.localizedDescription
                    GoogleAuthService.shared.authState = .signedOut
                }
            }
        }
    }
}
