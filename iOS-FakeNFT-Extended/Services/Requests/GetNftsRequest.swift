//
//  GetNftsRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 29.11.2026.
//
import Foundation

struct GetNftsRequest: NetworkRequest {
    var endpoint: URL? {
        URL(string: "https://d5dn3j2ouj72b0ejt1jg.apigw.yandexcloud.net/api/v1/nft/")
    }
    var httpMethod: HttpMethod { .get }
    var dto: Encodable? { nil }
}
