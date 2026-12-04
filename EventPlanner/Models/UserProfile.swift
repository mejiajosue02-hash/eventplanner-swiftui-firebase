import Foundation
import FirebaseFirestore

struct UserProfile: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var email: String
    var organization: String
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case email
        case organization
        case createdAt
    }
}