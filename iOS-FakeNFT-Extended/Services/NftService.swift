import Foundation

@MainActor
protocol NftService: Sendable {
    func loadNft(id: String) async throws -> Nft
    func fetchNFTs(ids: [String]) async throws -> [Nft]
    func loadNfts(ids: [String]) async throws -> [Nft]
}

@MainActor
final class NftServiceImpl: NftService {
    
    private let networkClient: NetworkClient
    private let storage: NftStorage
    
    init(networkClient: NetworkClient, storage: NftStorage) {
        self.storage = storage
        self.networkClient = networkClient
    }
    
    func loadNft(id: String) async throws -> Nft {
        if let nft = await storage.getNft(with: id) {
            return nft
        }
        
        let request = NFTRequest(id: id)
        let nft: Nft = try await networkClient.send(request: request)
        guard nft.id == id else {
            throw CatalogServiceError.nftIDMismatch(expected: id, received: nft.id)
        }
        await storage.saveNft(nft)
        return nft
    }
    
    func fetchNFTs(ids: [String]) async throws -> [Nft] {
        let request = GetNftsRequest()
        let allNfts: [Nft] = try await networkClient.send(request: request)
        let userNfts = allNfts.filter { ids.contains($0.id) }
        
        return userNfts
    }

    func loadNfts(ids: [String]) async throws -> [Nft] {
        try await withThrowingTaskGroup(of: (Int, Nft).self) { group in
            let maxConcurrentRequests = 4
            var results = Array<Nft?>(repeating: nil, count: ids.count)

            for (index, id) in ids.enumerated() {
                if index >= maxConcurrentRequests,
                   let (finishedIndex, nft) = try await group.next() {
                    results[finishedIndex] = nft
                }

                group.addTask {
                    try Task.checkCancellation()
                    return (index, try await self.loadNft(id: id))
                }
            }

            for try await (index, nft) in group {
                results[index] = nft
            }

            try Task.checkCancellation()
            return results.compactMap { $0 }
        }
    }
}
