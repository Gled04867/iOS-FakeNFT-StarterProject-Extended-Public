import Foundation

struct Nft: Decodable, Sendable {
    let id: String
    let images: [URL]
    let name: String?
    let rating: Int?
    let price: Double?
}
