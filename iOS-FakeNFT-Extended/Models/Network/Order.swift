import Foundation

struct Order: Codable, Sendable {
    let id: String
    var nfts: [String]
}
