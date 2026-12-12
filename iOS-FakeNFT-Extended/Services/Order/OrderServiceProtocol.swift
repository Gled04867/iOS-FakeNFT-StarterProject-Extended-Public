protocol OrderServiceProtocol: Sendable {
    func loadOrder() async throws -> Order
    func updateOrder(nftIDs: [String]) async throws -> Order
    func payOrder(currencyID: String) async throws -> PaymentResponse
    func setInCart(nftID: String, isInCart: Bool) async throws -> Order
}
