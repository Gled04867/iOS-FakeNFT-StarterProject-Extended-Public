import Foundation

struct OrderRequest: NetworkRequest {
    var nftIDs: [String]? = nil

    var httpMethod: HttpMethod { nftIDs == nil ? .get : .put }

    var formBody: Data? {
        guard let nftIDs else { return nil }
        if nftIDs.isEmpty {
            return Data()
        }
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "nfts", value: nftIDs.joined(separator: ","))]
        return components.percentEncodedQuery?.data(using: .utf8)
    }

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/orders/1")
    }
}
