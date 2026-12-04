import Observation

@MainActor
@Observable
final class StatisticsCollectionViewModel {
    enum State {
        case loading
        case loaded([Nft])
        case failed
    }

    enum Update {
        case favorite(id: String, isFavorite: Bool)
        case cart(id: String, isInCart: Bool)
    }

    private(set) var state: State = .loading
    private(set) var favoriteNFTIDs: Set<String> = []
    private(set) var cartNFTIDs: Set<String> = []
    private(set) var pendingUpdate: Update?
    var showsUpdateError = false
    private var failedUpdate: Update?
    private let nftIDs: [String]
    private let nftService: NftService
    private let profileService: ProfileService
    private let orderService: OrderService

    init(nftIDs: [String], nftService: NftService, profileService: ProfileService, orderService: OrderService) {
        self.nftIDs = nftIDs
        self.nftService = nftService
        self.profileService = profileService
        self.orderService = orderService
    }

    func load() async {
        guard !nftIDs.isEmpty else {
            state = .loaded([])
            return
        }

        state = .loading
        do {
            async let profile = try? profileService.loadProfile()
            async let order = try? orderService.loadOrder()
            let nfts = try await nftService.loadNfts(ids: nftIDs)
            let (loadedProfile, loadedOrder) = await (profile, order)
            try Task.checkCancellation()
            if let loadedProfile {
                favoriteNFTIDs = Set(loadedProfile.likes)
            }
            if let loadedOrder {
                cartNFTIDs = Set(loadedOrder.nfts)
            }
            state = .loaded(nfts)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }

    func toggleFavorite(id: String) async {
        await update(.favorite(id: id, isFavorite: !favoriteNFTIDs.contains(id)))
    }

    func toggleCart(id: String) async {
        await update(.cart(id: id, isInCart: !cartNFTIDs.contains(id)))
    }

    func retryUpdate() async {
        guard let failedUpdate else { return }
        await update(failedUpdate)
    }

    func dismissUpdateError() {
        failedUpdate = nil
    }

    private func update(_ update: Update) async {
        guard pendingUpdate == nil else { return }
        failedUpdate = nil
        pendingUpdate = update
        defer { pendingUpdate = nil }

        do {
            switch update {
            case .favorite(let id, let isFavorite):
                let profile = try await profileService.setFavorite(id: id, isFavorite: isFavorite)
                favoriteNFTIDs = Set(profile.likes)
            case .cart(let id, let isInCart):
                let order = try await orderService.setInCart(id: id, isInCart: isInCart)
                cartNFTIDs = Set(order.nfts)
            }
        } catch {
            guard !Task.isCancelled else { return }
            failedUpdate = update
            showsUpdateError = true
        }
    }
}
