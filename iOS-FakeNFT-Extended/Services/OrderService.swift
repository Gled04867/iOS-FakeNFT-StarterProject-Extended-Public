import Foundation

protocol OrderService: Sendable {
    func loadOrder() async throws -> Order
    func updateOrder(nfts: [String]) async throws -> Order
    func setInCart(id: String, isInCart: Bool) async throws -> Order
}

actor OrderServiceImpl: OrderService {
    private enum UpdateError: Error {
        case inProgress
    }

    private let networkClient: NetworkClient
    private var isUpdatingCart = false

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func loadOrder() async throws -> Order {
        try await networkClient.send(request: OrderRequest())
    }

    func updateOrder(nfts: [String]) async throws -> Order {
        try await networkClient.send(request: OrderRequest(nfts: nfts))
    }

    func setInCart(id: String, isInCart: Bool) async throws -> Order {
        guard !isUpdatingCart else { throw UpdateError.inProgress }
        isUpdatingCart = true
        defer { isUpdatingCart = false }

        let order = try await loadOrder()
        guard order.nfts.contains(id) != isInCart else { return order }
        let nfts = isInCart ? order.nfts + [id] : order.nfts.filter { $0 != id }

        try Task.checkCancellation()
        return try await updateOrder(nfts: nfts)
    }
}
