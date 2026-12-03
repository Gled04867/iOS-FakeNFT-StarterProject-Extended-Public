//
//  Order.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

struct Order: Codable, Sendable {
    let id: String
    var nfts: [String]
}
