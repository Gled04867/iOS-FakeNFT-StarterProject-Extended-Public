/*import Observation

@MainActor
@Observable
final class StatisticsCollectionViewModel {
    private(set) var state: StatisticsCollectionState = .loading
    private(set) var updateState: StatisticsCollectionUpdateState = .idle
    private(set) var favoriteNFTIDs: Set<String> = []
    private(set) var cartNFTIDs: Set<String> = []
    private let collectionNFTIDs: [String]
    private let nftService: NftService
    private let profileService: ProfileService
    private let orderService: OrderServiceProtocol

    var pendingUpdate: StatisticsCollectionUpdate? {
        guard case .updating(let update) = updateState else { return nil }
        return update
    }

    var failedUpdate: StatisticsCollectionUpdate? {
        guard case .failure(let update, _) = updateState else { return nil }
        return update
    }

    init(
        collectionNFTIDs: [String],
        nftService: NftService,
        profileService: ProfileService,
        orderService: OrderServiceProtocol
    ) {
        self.collectionNFTIDs = collectionNFTIDs
        self.nftService = nftService
        self.profileService = profileService
        self.orderService = orderService
    }

    func load() async {
        guard !collectionNFTIDs.isEmpty else {
            state = .loaded([])
            return
        }

        state = .loading
        do {
            async let profile = profileService.loadProfile()
            async let order = orderService.loadOrder()
            async let nfts = nftService.loadNfts(ids: collectionNFTIDs)
            let (loadedProfile, loadedOrder, loadedNFTs) = try await (profile, order, nfts)
            try Task.checkCancellation()
            favoriteNFTIDs = Set(loadedProfile.likes)
            cartNFTIDs = Set(loadedOrder.nfts)
            state = .loaded(loadedNFTs)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(error)
        }
    }

    func toggleFavorite(nftID: String) async {
        await performUpdate(.favorite(nftID: nftID, isFavorite: !favoriteNFTIDs.contains(nftID)))
    }

    func toggleCart(nftID: String) async {
        await performUpdate(.cart(nftID: nftID, isInCart: !cartNFTIDs.contains(nftID)))
    }

    func dismissUpdateError() {
        guard case .failure = updateState else { return }
        updateState = .idle
    }

    func performUpdate(_ update: StatisticsCollectionUpdate) async {
        guard pendingUpdate == nil, case .loaded = state else { return }
        updateState = .updating(update)

        do {
            switch update {
            case .favorite(let nftID, let isFavorite):
                let profile = try await profileService.setFavorite(id: nftID, isFavorite: isFavorite)
                favoriteNFTIDs = Set(profile.likes)
            case .cart(let nftID, let isInCart):
                let order = try await orderService.setInCart(nftID: nftID, isInCart: isInCart)
                cartNFTIDs = Set(order.nfts)
            }
            updateState = .success
        } catch {
            updateState = Task.isCancelled ? .idle : .failure(update, error)
        }
    }
}*/
