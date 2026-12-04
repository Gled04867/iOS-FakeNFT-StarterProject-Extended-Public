import Foundation

protocol OrderService: Sendable {
    func loadOrder() async throws -> Order
    func updateOrder(nfts: [String]) async throws -> Order
    func toggleCart(id: String) async throws -> Order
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

    func toggleCart(id: String) async throws -> Order {
        guard !isUpdatingCart else { throw UpdateError.inProgress }
        isUpdatingCart = true
        defer { isUpdatingCart = false }

        let order = try await loadOrder()
        let nfts = order.nfts.contains(id) ? order.nfts.filter { $0 != id } : order.nfts + [id]

        try Task.checkCancellation()
        return try await updateOrder(nfts: nfts)
    }
}
