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
    private(set) var isUpdating = false
    private(set) var hasLoaded = false

    init(
        orderService: OrderService,
        profileService: ProfileService
    ) {
        self.orderService = orderService
        self.profileService = profileService
    }

    func load() async {
        guard !isLoading, !hasLoaded else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            async let order = orderService.loadOrder()
            async let loadedProfile = profileService.loadProfile()

            let (orderResult, profileResult) = try await (order, loadedProfile)

            cartIDs = Set(orderResult.nfts)
            favoriteIDs = Set(profileResult.likes)
            profile = profileResult
            hasLoaded = true
        } catch {
            print("NFT action store load error:", error)
        }
    }

    func toggleCart(for id: String) async {
        guard hasLoaded, !isUpdating else { return }

        isUpdating = true
        defer { isUpdating = false }

        var updatedIDs = cartIDs

        if updatedIDs.contains(id) {
            updatedIDs.remove(id)
        } else {
            updatedIDs.insert(id)
        }

        do {
            let order = try await orderService.updateOrder(nfts: Array(updatedIDs))
            cartIDs = Set(order.nfts)
        } catch {
            print("Cart update error:", error)
        }
    }

    func toggleFavorite(for id: String) async {
        guard hasLoaded, !isUpdating, var updatedProfile = profile else { return }

        isUpdating = true
        defer { isUpdating = false }

        var updatedIDs = favoriteIDs

        if updatedIDs.contains(id) {
            updatedIDs.remove(id)
        } else {
            updatedIDs.insert(id)
        }

        updatedProfile.likes = Array(updatedIDs)

        do {
            let result = try await profileService.updateProfile(updatedProfile)
            profile = result
            favoriteIDs = Set(result.likes)
        } catch {
            print("Favorite update error:", error)
        }
    }
}
