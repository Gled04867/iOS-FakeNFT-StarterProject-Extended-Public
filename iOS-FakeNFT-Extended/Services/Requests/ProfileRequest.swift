import Foundation

enum ProfileRequest: NetworkRequest {
    case load
    case updateLikes([String])

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }

    var httpMethod: HttpMethod {
        switch self {
        case .load: .get
        case .updateLikes: .put
        }
    }

    var formParameters: [(String, String)]? {
        guard case .updateLikes(let likes) = self else { return nil }
        return likes.isEmpty ? [("likes", "null")] : likes.map { ("likes", $0) }
    }
}
