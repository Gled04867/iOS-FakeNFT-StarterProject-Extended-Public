//
//  MyNftViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 29.11.2026.
//

import Foundation
import SwiftUI

@MainActor
class MyNftViewModel: ObservableObject {
    @Published var nfts: [Nft] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let nftService: NftService
    
    private let myNftIds: [String]
    
    init(myNftIds: [String], services: ServicesAssembly) {
        self.myNftIds = myNftIds
        self.nftService = services.nftService
    }
    
    func loadNfts() async {
        isLoading = true
        errorMessage = nil
        var loadedNfts: [Nft] = []
        
        await withTaskGroup(of: Nft?.self) { group in
            for id in myNftIds {
                group.addTask {
                    do {
                        return try await self.nftService.loadNft(id: id)
                    } catch {
                        
                        print("❌ Ошибка загрузки NFT \(id): \(error)")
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
        if loadedNfts.isEmpty && !myNftIds.isEmpty {
            errorMessage = "Не удалось загрузить NFT"
        }
        
        self.nfts = loadedNfts.sorted { $0.name < $1.name }
        isLoading = false
    }
}
