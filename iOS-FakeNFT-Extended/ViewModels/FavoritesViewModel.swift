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
    var likedIds: [String]
    
    private let nftService: NftService
    private let profileService: ProfileServiceProtocol
    
    init(favoriteIds: [String], services: ServicesAssembly) {
        self.likedIds = favoriteIds
        self.nftService = services.nftService
        self.profileService = services.profileService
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
    
    func isLiked(_ id: String) -> Bool {
        likedIds.contains(id)
    }
    
    
    // Метод для удаления из избранного
    
    func unlikeNft(_ id: String) {
        guard likedIds.contains(id) else { return }
        
        let previousLikedIds = likedIds
        likedIds.removeAll { $0 == id }
        
        Task { [weak self] in
            guard let self else { return }
            do {
                let updatedProfile = try await self.profileService.updateLikes(likedIds)
                self.likedIds = updatedProfile.likes
                self.nfts.removeAll { $0.id == id }
            } catch {
                // 3. Откат при ошибке
                self.likedIds = previousLikedIds
                self.errorMessage = "Не удалось убрать из избранного"
                print("❌ Ошибка снятия лайка: \(error)")
            }
        }
    }
}
