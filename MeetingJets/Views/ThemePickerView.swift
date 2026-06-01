import SwiftUI

struct ThemePickerView: View {
    @EnvironmentObject var themeManager: ThemeManager

    let categories: [(String, ThemeCategory)] = [
        ("GENERAL", .general), ("GIRLY", .girly), ("WILDCARD", .wildcard)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("THEMES")
                .font(themeManager.font(named: themeManager.current.fontMono, size: 9))
                .foregroundColor(themeManager.current.textMuted)
                .frame(maxWidth: .infinity, alignment: .center)

            ForEach(categories, id: \.0) { label, category in
                let themes = ThemeManager.allThemes.filter { $0.category == category }
                if !themes.isEmpty {
                    Text(label)
                        .font(.system(size: 7, weight: .semibold, design: .monospaced))
                        .foregroundColor(themeManager.current.textMuted)
                        .padding(.leading, 2)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                        ForEach(themes, id: \.id) { theme in
                            ThemeCard(theme: theme, isActive: themeManager.current.id == theme.id)
                                .onTapGesture { themeManager.select(theme) }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }
}

struct ThemeCard: View {
    let theme: any AppTheme
    let isActive: Bool
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                LinearGradient(colors: [theme.backgroundPrimary, theme.backgroundSecondary],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                Text(theme.icon)
                    .font(.system(size: 16))
            }
            .frame(height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 7))
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .stroke(isActive ? theme.accent : Color.gray.opacity(0.3), lineWidth: isActive ? 2 : 0.5)
            )
            .overlay(
                Group {
                    if isActive {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 10))
                            .foregroundColor(theme.accent)
                            .padding(3)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    }
                }
            )

            Text(theme.displayName)
                .font(.system(size: 7, weight: isActive ? .bold : .regular))
                .foregroundColor(themeManager.current.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}
