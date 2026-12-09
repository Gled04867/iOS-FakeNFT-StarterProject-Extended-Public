import Foundation

struct Currency: Decodable, Identifiable, Sendable {
    let id: String
    let title: String
    let name: String
    let imageURL: URL

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case name
        case imageURL = "image"
    }
}
