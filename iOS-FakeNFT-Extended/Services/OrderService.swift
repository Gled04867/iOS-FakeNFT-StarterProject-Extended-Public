import Foundation

protocol OrderService: Sendable {
    func loadOrder() async throws -> Order
    func updateOrder(nftIDs: [String]) async throws -> Order
    func payOrder(currencyID: String) async throws -> PaymentResponse
}

actor OrderServiceImpl: OrderService {
    private let networkClient: NetworkClient
    
    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }
    
    func loadOrder() async throws -> Order {
        try await networkClient.send(request: OrderRequest())
    }

    func updateOrder(nftIDs: [String]) async throws -> Order {
        try await networkClient.send(request: OrderRequest(nftIDs: nftIDs))
    }
    
    func payOrder(currencyID: String) async throws -> PaymentResponse {
        try await networkClient.send(request: PaymentRequest(currencyID: currencyID))
    }
}
