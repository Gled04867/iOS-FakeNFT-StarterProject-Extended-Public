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
    private let onCartChange: ([String]) -> Void

    init(cartService: CartService, onCartChange: @escaping ([String]) -> Void) {
        self.cartService = cartService
        self.onCartChange = onCartChange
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

            setCartNfts(loadedNfts)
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
        setCartNfts(nfts.filter { $0.id != id })
    }
    
    func applyClearedOrder() {
        setCartNfts([])
    }

    private func setCartNfts(_ updatedNfts: [Nft]) {
        nfts = updatedNfts
        state = updatedNfts.isEmpty ? .empty : .loaded
        onCartChange(updatedNfts.map(\.id))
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
