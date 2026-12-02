import Foundation

struct StatisticsUser: Decodable, Identifiable, Sendable {
    let id: String
    let name: String
    let avatar: String?
    let description: String?
    let website: String?
    let nfts: [String]

    var websiteURL: URL? {
        guard let website = website?.trimmingCharacters(in: .whitespacesAndNewlines),
              !website.isEmpty else {
            return nil
        }
        return URL(string: website)
    }
}
