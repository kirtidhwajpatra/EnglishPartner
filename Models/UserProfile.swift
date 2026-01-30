import Foundation

struct UserProfile: Codable, Identifiable {
    var id: String?
    var displayName: String
    var age: Int
    var gender: String // "male", "female", "other"
    var phoneNumber: String
    var profilePictureURL: String?
    var isPro: Bool = false
    var createdAt: Date = Date()
    
    enum CodingKeys: String, CodingKey {
        case id
        case displayName
        case age
        case gender
        case phoneNumber
        case profilePictureURL
        case isPro
        case createdAt
    }
}
