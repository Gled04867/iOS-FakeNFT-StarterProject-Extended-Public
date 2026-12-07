//
//  Profile.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

struct Profile: Codable, Sendable {
    let id: String
    let name: String
    let avatar: URL?
    let description: String
    let website: URL?
    let nfts: [String]
    let likes: [String]

    func updatingLikes(_ likes: [String]) -> Profile {
        Profile(
            id: id,
            name: name,
            avatar: avatar,
            description: description,
            website: website,
            nfts: nfts,
            likes: likes
        )
    }
}
