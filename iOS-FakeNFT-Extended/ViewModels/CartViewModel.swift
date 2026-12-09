import Foundation
import Observation

@Observable
@MainActor
final class CartViewModel {

    enum State {
        case loading
        case loaded
        case empty
        case error
    }

    enum SortOption: String {
        case name
        case price
        case rating
    }

    private(set) var state: State = .loading
    private(set) var nfts: [Nft] = []
    private(set) var isRemovingNft = false
    private(set) var isLoadingCart = false

    var nftCount: Int {
        nfts.count
    }

    var totalPrice: Double {
        nfts.reduce(0) { $0 + $1.price }
    }

    private let cartService: CartService

    init(cartService: CartService) {
        self.cartService = cartService
    }

    func loadCart() async {
        guard !isLoadingCart, !isRemovingNft else { return }
        isLoadingCart = true
        defer { isLoadingCart = false }

        let previousState = state
        if nfts.isEmpty || state == .error {
            state = .loading
        }

        do {
            let loadedNfts = try await cartService.loadCartNfts()
            try Task.checkCancellation()

            nfts = loadedNfts
            state = nfts.isEmpty ? .empty : .loaded
        } catch is CancellationError {
            state = previousState
        } catch let error as URLError where error.code == .cancelled {
            state = previousState
        } catch {
            state = .error
        }
    }

    func removeNft(id: String) async throws {
        guard !isLoadingCart, !isRemovingNft else { return }
        isRemovingNft = true
        defer { isRemovingNft = false }

        try await cartService.removeNft(id: id)
        nfts.removeAll { $0.id == id }
        state = nfts.isEmpty ? .empty : .loaded
    }
    
    func applyClearedOrder() {
        nfts.removeAll()
        state = .empty
    }

    func sortedNfts(by option: SortOption) -> [Nft] {
        switch option {
        case .name:
            return nfts.sorted {
                $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
        case .price:
            return nfts.sorted { $0.price < $1.price }
        case .rating:
            return nfts.sorted { $0.rating > $1.rating }
        }
    }
}
