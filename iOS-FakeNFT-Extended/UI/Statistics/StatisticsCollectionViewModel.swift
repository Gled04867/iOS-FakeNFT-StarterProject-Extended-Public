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
        guard let profile = try? await profileService.toggleFavorite(id: id) else { return }
        favoriteNFTIDs = Set(profile.likes)
    }

    func toggleCart(id: String) async {
        guard let order = try? await orderService.toggleCart(id: id) else { return }
        cartNFTIDs = Set(order.nfts)
    }
}
