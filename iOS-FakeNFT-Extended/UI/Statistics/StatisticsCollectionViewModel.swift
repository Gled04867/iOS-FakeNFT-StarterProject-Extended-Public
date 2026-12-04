import Observation

@MainActor
@Observable
final class StatisticsCollectionViewModel {
    enum State {
        case loading
        case loaded([Nft])
        case failed
    }

    private(set) var state: State = .loading
    private(set) var favoriteNFTIDs: Set<String> = []
    private(set) var cartNFTIDs: Set<String> = []
    private let nftIDs: [String]
    private let nftService: NftService

    init(nftIDs: [String], nftService: NftService) {
        self.nftIDs = nftIDs
        self.nftService = nftService
    }

    func load() async {
        state = .loading
        do {
            let nfts = try await nftService.loadNfts(ids: nftIDs)
            try Task.checkCancellation()
            state = .loaded(nfts)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }

    func toggleFavorite(id: String) {
        if !favoriteNFTIDs.insert(id).inserted {
            favoriteNFTIDs.remove(id)
        }
    }

    func toggleCart(id: String) {
        if !cartNFTIDs.insert(id).inserted {
            cartNFTIDs.remove(id)
        }
    }
}
