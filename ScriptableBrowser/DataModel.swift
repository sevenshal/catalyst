
import Foundation

// Data model for a website
struct Website: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var url: String
    var scriptID: UUID? // Optional ID of the UserScript to apply
}

// Data model for a user-provided script
struct UserScript: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var script: String
}
