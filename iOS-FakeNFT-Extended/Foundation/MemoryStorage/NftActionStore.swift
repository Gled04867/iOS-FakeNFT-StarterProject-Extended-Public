//
//  NftActionStore.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation
import Observation

@Observable
@MainActor
final class NftActionStore {
    private let orderService: OrderService
    private let profileService: ProfileService

    private(set) var cartIDs: Set<String> = []
    private(set) var favoriteIDs: Set<String> = []

    private var profile: Profile?
    private(set) var isLoading = false

    init(
        orderService: OrderService,
        profileService: ProfileService
    ) {
        self.orderService = orderService
        self.profileService = profileService
    }

    func load() async {
        guard !isLoading else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            async let order = orderService.loadOrder()
            async let loadedProfile = profileService.loadProfile()

            let (orderResult, profileResult) = try await (order, loadedProfile)

            cartIDs = Set(orderResult.nfts)
            favoriteIDs = Set(profileResult.likes)
            profile = profileResult
        } catch {
            print("NFT ACTION STORE LOAD ERROR:", error)
        }
    }
}
