//
//  OrderRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

struct OrderRequest: NetworkRequest {
    let nfts: [String]?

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
