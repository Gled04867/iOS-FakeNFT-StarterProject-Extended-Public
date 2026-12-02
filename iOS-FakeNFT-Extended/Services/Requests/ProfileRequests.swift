//
//  ProfileRequests.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 26.11.2026.
//

import Foundation
struct GetProfileRequest: NetworkRequest {
    let id: String
    
    var endpoint: URL? {
        URL(string: "https://d5dn3j2ouj72b0ejucbl.apigw.yandexcloud.net/api/v1/profile/1")
            }
        }

struct UpdateProfileRequest: NetworkRequest {
    let id: String
    let dto: Encodable?
    
    var endpoint: URL? {
        URL(string: "https://d5dn3j2ouj72b0ejucbl.apigw.yandexcloud.net/api/v1/profile/1")
    }
    var httpMethod: HttpMethod { .put }
    var contentType: String { "application/x-www-form-urlencoded" }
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
