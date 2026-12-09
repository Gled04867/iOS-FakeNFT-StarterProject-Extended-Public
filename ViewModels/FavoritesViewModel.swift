//
//  FavoritesViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 29.11.2026.
//

import Foundation
import Observation

@Observable
@MainActor
class FavoritesViewModel {
    var nfts: [Nft] = []
    var isLoading = false
    var errorMessage: String?
    var likedIds: [String] = []

    private let nftService: NftService
    private let actionStore: NftActionStore

    init(services: ServicesAssembly) {
        self.nftService = services.nftService
        self.actionStore = services.nftActionStore
    }

    func loadNfts() async {
        isLoading = true
        errorMessage = nil
        await actionStore.load()

        if let error = actionStore.error {
            errorMessage = "Не удалось загрузить избранное: \(error)"
            isLoading = false
            return
        }

        defer { isLoading = false }

        likedIds = Array(actionStore.favoriteIDs)

        var loadedNfts: [Nft] = []

        await withTaskGroup(of: Nft?.self) { group in
            for id in likedIds {
                group.addTask {
                    do {
                        return try await self.nftService.loadNft(id: id)
                    } catch {
                        print("❌ Ошибка загрузки избранного \(id): \(error)")
                        return nil
                    }
                }
            }

            for await nft in group {
                if let nft {
                    loadedNfts.append(nft)
                }
            }
        }

        if loadedNfts.isEmpty && !likedIds.isEmpty {
            errorMessage = "Не удалось загрузить избранные NFT"
        }

        nfts = loadedNfts.sorted { $0.name < $1.name }
        isLoading = false
    }

    func isLiked(_ id: String) -> Bool {
        actionStore.favoriteIDs.contains(id)
    }

    func unlikeNft(_ id: String) async {
        guard actionStore.favoriteIDs.contains(id) else { return }

        await actionStore.toggleFavorite(for: id)

        likedIds = Array(actionStore.favoriteIDs)

        if !actionStore.favoriteIDs.contains(id) {
            nfts.removeAll { $0.id == id }
        } else {
            errorMessage = "Не удалось убрать из избранного"
        }
    }
}
