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

/*import Foundation
import SwiftUI

enum NftSortOption: String {
    case byPrice = "По цене"
    case byRating = "По рейтингу"
    case byName = "По названию"
}

@MainActor
class MyNftViewModel: ObservableObject {
    @Published var nfts: [Nft] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @Published var currentSort: NftSortOption = .byRating {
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
        isLoading = true
        errorMessage = nil
        try? await Task.sleep(nanoseconds: 1_000_000_000) // Имитация загрузки 1 сек
        
        self.nfts = [
            Nft(id: "1", name: "Lilo", images: [URL(string: "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Mowgli/1.png")!], rating: 5, price: 1.78, author: "John Doe", description: "", website: "", createdAt: ""),
            Nft(id: "2", name: "Spring", images: [URL(string: "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Helga/1.png")!], rating: 3, price: 2.50, author: "Jane Smith", description: "", website: "", createdAt: ""),
            Nft(id: "3", name: "April", images: [URL(string: "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Mowgli/2.png")!], rating: 4, price: 1.78, author: "John Doe", description: "", website: "", createdAt: "")
        ]
        sortNfts()
        isLoading = false
    }
    private func sortNfts() {
        switch currentSort {
        case .byPrice:
            nfts.sort { $0.price > $1.price } // Дорогие сначала
        case .byRating:
            nfts.sort { $0.rating > $1.rating } // Высокий рейтинг сначала
        case .byName:
            nfts.sort { $0.name < $1.name } // По алфавиту (А-Я)
        }
    }
}*/
        
        
        
        
       
