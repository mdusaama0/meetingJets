import Foundation

struct CalendarListResponse: Codable {
    let items: [CalendarListEntry]?
}

struct CalendarListEntry: Codable {
    let id: String
    let summary: String?
    let backgroundColor: String?
    let primary: Bool?
    let selected: Bool?
    let accessRole: String?
}

struct CalendarEventsResponse: Codable {
    let items: [CalendarEvent]?
    let nextPageToken: String?
}

struct CalendarEvent: Codable {
    let id: String
    let summary: String?
    let start: EventDateTime
    let end: EventDateTime
    let status: String?
    let attendees: [EventAttendee]?
    let hangoutLink: String?
    let conferenceData: ConferenceData?
    let description: String?
    let location: String?
    let htmlLink: String?
    let recurringEventId: String?
    let organizer: EventOrganizer?
}

struct EventOrganizer: Codable {
    let email: String?
    let self_: Bool?
    enum CodingKeys: String, CodingKey {
        case email
        case self_ = "self"
    }
}

struct EventDateTime: Codable {
    let dateTime: String?
    let date: String?
    let timeZone: String?
}

struct EventAttendee: Codable {
    let email: String?
    let displayName: String?
    let responseStatus: String?
    let self_: Bool?
    let organizer: Bool?
    enum CodingKeys: String, CodingKey {
        case email, displayName, responseStatus, organizer
        case self_ = "self"
    }
}

struct ConferenceData: Codable {
    let entryPoints: [EntryPoint]?
}

struct EntryPoint: Codable {
    let entryPointType: String?
    let uri: String?
}
