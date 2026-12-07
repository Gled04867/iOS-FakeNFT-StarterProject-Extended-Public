import Foundation

<<<<<<< HEAD
struct Nft: Decodable, Identifiable {
=======
struct Nft: Decodable, Sendable {
>>>>>>> e51f9c1fcb5e7b6290fb927a5a367a3667febe61
    let id: String
    let name: String
    let images: [URL]
<<<<<<< HEAD
    let rating: Int
    let price: Double
    let author: String
    let description: String
    let website: String
    let createdAt: String
=======
    let name: String?
    let rating: Int?
    let price: Double?
>>>>>>> e51f9c1fcb5e7b6290fb927a5a367a3667febe61
}
