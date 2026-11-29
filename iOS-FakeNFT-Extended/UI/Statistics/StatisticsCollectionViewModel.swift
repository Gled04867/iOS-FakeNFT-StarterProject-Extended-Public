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
}
