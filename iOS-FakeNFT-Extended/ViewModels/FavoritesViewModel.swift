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
  /*  @Published var nfts: [Nft] = []
    @Published var isLoading = false
    @Published var errorMessage: String?*/
    
    
    var nfts: [Nft] = []
    var isLoading = false
    var errorMessage: String?
    // Массив ID избранных NFT (из профиля)
    let likedIds: [String]
    
    private let nftService: NftService
    
    init(favoriteIds: [String], services: ServicesAssembly) {
        self.likedIds = favoriteIds
        self.nftService = services.nftService
    }
    
    func loadNfts() async {
        isLoading = true
        errorMessage = nil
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
                if let nft = nft {
                    loadedNfts.append(nft)
                }
            }
        }
        
        if loadedNfts.isEmpty && !likedIds.isEmpty {
            errorMessage = "Не удалось загрузить избранные NFT"
        }
        
        self.nfts = loadedNfts.sorted { $0.name < $1.name }
        isLoading = false
    }
    
    // Метод для удаления из избранного (если нужно будет реализовать)
    func unlikeNft(_ id: String) {
        // Здесь будет вызов API для удаления лайка
    }
}
