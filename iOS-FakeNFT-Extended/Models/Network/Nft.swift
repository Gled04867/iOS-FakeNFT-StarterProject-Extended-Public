import Foundation

struct Nft: Decodable, Identifiable, Sendable {
    let id: String
    let name: String?
    let images: [URL]
    let rating: Int?
    let price: Double?
    let author: String
    let description: String
    let website: String
    let createdAt: String
}
