import SwiftUI

struct GoogleCalendar: Identifiable {
    let id: String
    let summary: String
    let backgroundColor: String
    let isPrimary: Bool
    var isEnabled: Bool

    var color: Color { Color(hex: backgroundColor) }
}
