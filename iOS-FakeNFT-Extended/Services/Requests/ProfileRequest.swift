//
//  ProfileRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

struct ProfileRequest: NetworkRequest {
    let profile: Profile?

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }

    var httpMethod: HttpMethod {
        profile == nil ? .get : .put
    }

    var formParameters: [(String, String)]? {
        guard let profile else { return nil }

        return [
            ("name", profile.name),
            ("description", profile.description),
            ("avatar", profile.avatar?.absoluteString ?? ""),
            ("website", profile.website?.absoluteString ?? "")
        ] + (profile.likes.isEmpty
             ? [("likes", "null")]
             : profile.likes.map { ("likes", $0) })
    }
}
