import Foundation

// MARK: - FlightGroup

struct FlightGroup: Identifiable {
    let id: UUID
    var meetings: [Meeting]   // sorted by priority descending; lead jet is first
    let earliestStart: Date   // earliest startTime in the group
    var launched: Bool = false

    var isConflict: Bool { meetings.count > 1 }
    var leadMeeting: Meeting? { meetings.first }
}

// MARK: - Priority score

func priorityScore(for meeting: Meeting) -> Int {
    var score = 0
    if meeting.meetingLink != nil { score += 50 }
    if meeting.isOrganizer        { score += 30 }
    score += min(meeting.attendeeCount * 3, 30)
    let dur = meeting.endTime.timeIntervalSince(meeting.startTime)
    if dur >= 3600       { score += 20 }
    else if dur >= 1800  { score += 10 }
    if meeting.isRecurring { score += 5 }
    return score
}

// MARK: - Manifest item

/// Flat item list used to render the flight manifest with optional conflict group headers.
struct ManifestItem: Identifiable {
    enum Content {
        case groupHeader(warningText: String)
        case meeting(Meeting, priorityRank: Int?)
    }
    let id = UUID()
    let content: Content
}
