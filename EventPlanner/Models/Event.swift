import Foundation
import FirebaseFirestore

enum EventCategory: String, CaseIterable, Codable, Identifiable {
    case academico = "Académico"
    case social = "Social"
    case deportivo = "Deportivo"
    case cultural = "Cultural"

    var id: String { rawValue }
}

struct Event: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var category: EventCategory
    var location: String
    var date: Date
    var maxCapacity: Int
    var organizerId: String
    var organizerName: String
    var attendees: [String]

    var availableSpots: Int {
        max(0, maxCapacity - attendees.count)
    }

    var isFull: Bool {
        attendees.count >= maxCapacity
    }
}