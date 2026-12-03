//
//  OrderService.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

protocol OrderService: Sendable {
    func loadOrder() async throws -> Order
    func updateOrder(nfts: [String]) async throws -> Order
}

actor OrderServiceImpl: OrderService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func loadOrder() async throws -> Order {
        try await networkClient.send(request: OrderRequest(nfts: nil))
    }

    func updateOrder(nfts: [String]) async throws -> Order {
        try await networkClient.send(request: OrderRequest(nfts: nfts))
    }
}
