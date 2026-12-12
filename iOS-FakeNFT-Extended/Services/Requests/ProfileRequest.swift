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

struct GetProfileRequest: NetworkRequest {
    let id: String

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }
}

struct UpdateProfileRequest: NetworkRequest {
    let id: String
    let name: String
    let description: String
    let website: String
    let avatar: String?
    let likes: [String]

    var dto: Encodable? { nil }

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/\(id)")
    }
    var httpMethod: HttpMethod { .put }

    var formParameters: [(String, String)]? {
            var params: [(String, String)] = [
                ("name", name),
                ("description", description),
                ("website", website)
            ]
            if let avatar = avatar, !avatar.isEmpty {
                params.append(("avatar", avatar))
            }
        for like in likes {
                    params.append(("likes", like))
                }
        return params
    }
}

struct UpdateProfileDto: Encodable {
    let name: String
    let description: String
    let website: String
    let avatar: String?
    let likes: [String]?


    func toFormURLEncoded() -> Data? {
        var components: [(String, String)] = [
            ("name", name),
            ("description", description),
            ("website", website)
        ]

        if let avatar, !avatar.isEmpty {
            components.append(("avatar", avatar))
        }

        if let likes {
            for id in likes {
                components.append(("likes", id))
            }
        }
        let body = components
            .map { "\(urlEncode($0.0))=\(urlEncode($0.1))" }
            .joined(separator: "&")

        return Data(body.utf8)
    }

    private func urlEncode(_ string: String) -> String {
        string.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? string
    }
}
