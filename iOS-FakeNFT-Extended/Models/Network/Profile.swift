//
//  Profile.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

struct Profile: Codable, Sendable {
    let id: String
    var name: String
    var avatar: URL?
    var description: String
    var website: URL?
    var nfts: [String]
    var likes: [String]
}
