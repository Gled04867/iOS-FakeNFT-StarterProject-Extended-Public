import Foundation

struct OrderRequest: NetworkRequest {
    let nfts: [String]?

    init(nfts: [String]? = nil) {
        self.nfts = nfts
    }

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/orders/1")
    }

    var httpMethod: HttpMethod {
        nfts == nil ? .get : .put
    }

    var formParameters: [(String, String)]? {
        guard let nfts else { return nil }

        if nfts.isEmpty {
            return [("nfts", "null")]
        }

        return nfts.map { ("nfts", $0) }
    }
}
