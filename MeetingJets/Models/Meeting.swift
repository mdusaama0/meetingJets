import SwiftUI
import Foundation

enum MeetingStatus: String, Codable {
    case standby
    case launching
    case airborne
    case departed
    case missed
}

struct Meeting: Identifiable {
    let id: UUID
    var googleEventId: String?
    let title: String
    var startTime: Date
    var endTime: Date
    let color: Color
    var imageName: String = ""
    var status: MeetingStatus = .standby
    var calendarName: String = ""
    var calendarColorHex: String = ""
    var meetingLink: URL? = nil
    var attendeeCount: Int = 0
    var isRecurring: Bool = false
    var htmlLink: String? = nil
    var urlOpened: Bool = false
    var isOrganizer: Bool = false

    // Demo meeting initializer (keeps existing call sites working)
    init(title: String, startTime: Date, color: Color, imageName: String = "") {
        self.id = UUID()
        self.googleEventId = nil
        self.title = title
        self.startTime = startTime
        self.endTime = startTime.addingTimeInterval(3600)
        self.color = color
        self.imageName = imageName
    }

    // Google Calendar meeting initializer
    init(googleEventId: String?, title: String, startTime: Date, endTime: Date,
         color: Color, imageName: String, calendarName: String, calendarColorHex: String,
         meetingLink: URL?, attendeeCount: Int, isRecurring: Bool, htmlLink: String?) {
        // Deterministic UUID so ForEach identity stays stable across refreshes
        if let eid = googleEventId {
            self.id = .deterministicFromString(eid)
        } else {
            self.id = UUID()
        }
        self.googleEventId = googleEventId
        self.title = title
        self.startTime = startTime
        self.endTime = endTime
        self.color = color
        self.imageName = imageName
        self.calendarName = calendarName
        self.calendarColorHex = calendarColorHex
        self.meetingLink = meetingLink
        self.attendeeCount = attendeeCount
        self.isRecurring = isRecurring
        self.htmlLink = htmlLink
    }

    var timeString: String {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f.string(from: startTime)
    }

    var statusLabel: String {
        switch status {
        case .standby:  return "STANDBY"
        case .launching: return "LAUNCH"
        case .airborne: return "AIRBORNE"
        case .departed: return "DEPARTED"
        case .missed:   return "MISSED"
        }
    }

    /// True when the meeting is finished or its scheduled window has ended.
    var isPastOrDone: Bool {
        switch status {
        case .departed, .missed: return true
        case .standby:           return endTime < Date()
        default:                 return false
        }
    }
}

// MARK: - Deterministic UUID from string

extension UUID {
    static func deterministicFromString(_ s: String) -> UUID {
        var h = [UInt8](repeating: 0, count: 16)
        for (i, byte) in s.utf8.enumerated() {
            h[i % 16] ^= byte
            h[(i &+ 7) % 16] = h[(i &+ 7) % 16] &+ byte
        }
        h[6] = (h[6] & 0x0f) | 0x40
        h[8] = (h[8] & 0x3f) | 0x80
        return UUID(uuid: (h[0], h[1], h[2], h[3], h[4], h[5], h[6], h[7],
                           h[8], h[9], h[10], h[11], h[12], h[13], h[14], h[15]))
    }
}

// MARK: - Demo colours

let jetColors: [Color] = [
    Color(hex: "#FF6B35"), Color(hex: "#E63946"), Color(hex: "#457B9D"),
    Color(hex: "#2A9D8F"), Color(hex: "#E9C46A"), Color(hex: "#F4A261"),
    Color(hex: "#264653"), Color(hex: "#6A0572")
]

// MARK: - Color hex initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a,r,g,b) = (255,(int>>8)*17,(int>>4 & 0xF)*17,(int & 0xF)*17)
        case 6: (a,r,g,b) = (255,int>>16,int>>8 & 0xFF,int & 0xFF)
        case 8: (a,r,g,b) = (int>>24,int>>16 & 0xFF,int>>8 & 0xFF,int & 0xFF)
        default:(a,r,g,b) = (1,1,1,0)
        }
        self.init(.sRGB,
                  red:     Double(r)/255,
                  green:   Double(g)/255,
                  blue:    Double(b)/255,
                  opacity: Double(a)/255)
    }
}
