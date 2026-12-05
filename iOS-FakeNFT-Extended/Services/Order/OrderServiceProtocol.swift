protocol OrderServiceProtocol: Sendable {
    func loadOrder() async throws -> Order
    func updateOrder(nftIDs: [String]) async throws -> Order
    func setInCart(nftID: String, isInCart: Bool) async throws -> Order
}
