import Foundation

enum ProfileRequest: NetworkRequest {
    case load
    case updateLikes([String])
    case updateProfile(Profile)

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }

    var httpMethod: HttpMethod {
        switch self {
        case .load:
            .get
        case .updateLikes, .updateProfile:
            .put
        }
    }

    var formParameters: [(String, String)]? {
        switch self {
        case .load:
            nil

        case .updateLikes(let likes):
            likes.isEmpty
                ? [("likes", "null")]
                : likes.map { ("likes", $0) }

        case .updateProfile(let profile):
            [
                ("name", profile.name),
                ("description", profile.description),
                ("avatar", profile.avatar?.absoluteString ?? ""),
                ("website", profile.website?.absoluteString ?? "")
            ] + (profile.likes.isEmpty
                 ? [("likes", "null")]
                 : profile.likes.map { ("likes", $0) })
        }
    }
}
