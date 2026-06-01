import SwiftUI
import Combine
import AppKit

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published private(set) var current: any AppTheme

    private let key = "selectedThemeId"

    static let allThemes: [any AppTheme] = [
        ArcadeTheme(), StickerTheme()
    ]

    private init() {
        let savedId = UserDefaults.standard.string(forKey: "selectedThemeId") ?? "arcade"
        let found = ThemeManager.allThemes.first(where: { $0.id == savedId })
        current = found ?? ArcadeTheme()
    }

    func select(_ theme: any AppTheme) {
        withAnimation(.easeInOut(duration: 0.3)) {
            current = theme
        }
        UserDefaults.standard.set(theme.id, forKey: key)
    }

    // Returns a Font, using custom font name if available, otherwise a suitable system fallback
    func font(named name: String, size: CGFloat, weight: Font.Weight = .regular) -> Font {
        if name.isEmpty {
            return .system(size: size, weight: weight)
        }
        if NSFont(name: name, size: size) != nil {
            return .custom(name, size: size)
        }
        let lower = name.lowercased()
        if lower.contains("mono") || lower.contains("courier") || lower.contains("pressstart") || lower.contains("sharetech") {
            return .system(size: size, weight: weight, design: .monospaced)
        }
        if lower.contains("rounded") {
            return .system(size: size, weight: weight, design: .rounded)
        }
        if lower.contains("bold") || lower.contains("heavy") || lower.contains("black") || lower.contains("bebas") || lower.contains("russo") || lower.contains("bangers") || lower.contains("bungee") || lower.contains("impact") || lower.contains("orbitron") || lower.contains("audiowide") {
            return .system(size: size, weight: .bold)
        }
        if lower.contains("italic") || lower.contains("script") || lower.contains("dancing") || lower.contains("satisfy") || lower.contains("caveat") || lower.contains("permanent") || lower.contains("zapf") || lower.contains("chancery") {
            return .system(size: size, weight: .regular, design: .serif).italic()
        }
        if lower.contains("chalk") {
            return .system(size: size, weight: weight, design: .rounded)
        }
        if lower.contains("georgia") || lower.contains("palatino") {
            return .system(size: size, weight: weight, design: .serif)
        }
        return .system(size: size, weight: weight)
    }
}
