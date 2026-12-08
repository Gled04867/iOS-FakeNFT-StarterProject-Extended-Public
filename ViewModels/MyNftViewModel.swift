//
//  MyNftViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 29.11.2026.
//

import Foundation
import Observation

enum NftSortOption: String, CaseIterable {
    case byPrice = "По цене"
    case byRating = "По рейтингу"
    case byName = "По названию"
}

@Observable
@MainActor
final class MyNftViewModel {
    var nfts: [Nft] = []
    var isLoading = false
    var errorMessage: String?
    
    var currentSort: NftSortOption = .byRating {
        didSet {
            sortNfts()
        }
    }
    
    private let nftService: NftService
    private let myNftIds: [String]
    
    init(myNftIds: [String], services: ServicesAssembly) {
        self.myNftIds = myNftIds
        self.nftService = services.nftService
    }
    
    func loadNfts() async {
        guard !myNftIds.isEmpty else {
            nfts = []
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let loadedNfts = try await nftService.fetchNFTs(ids: myNftIds)
            self.nfts = loadedNfts
            sortNfts()
        } catch {
            print("❌ Ошибка загрузки NFT: \(error)")
            errorMessage = "Не удалось загрузить NFT"
        }
        
        isLoading = false
    }
    
    private func sortNfts() {
        switch currentSort {
        case .byPrice:
            nfts.sort { $0.price > $1.price }
        case .byRating:
            nfts.sort { $0.rating > $1.rating }
        case .byName:
            nfts.sort { $0.name < $1.name }
        }
    }
}
