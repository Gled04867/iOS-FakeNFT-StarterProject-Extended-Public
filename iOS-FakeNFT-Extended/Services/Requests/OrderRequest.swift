import Foundation

struct OrderRequest: NetworkRequest {
    let nftIDs: [String]?

    init(nftIDs: [String]? = nil) {
        self.nftIDs = nftIDs
    }

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/orders/1")
    }

    var httpMethod: HttpMethod {
        nftIDs == nil ? .get : .put
    }

    var formParameters: [(String, String)]? {
        guard let nftIDs else { return nil }

        if nftIDs.isEmpty {
            return [("nfts", "null")]
        }

        return nftIDs.map { ("nfts", $0) }
    }
}
