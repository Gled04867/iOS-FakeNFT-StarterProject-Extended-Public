actor OrderService: OrderServiceProtocol {

    // MARK: - Private Properties

    private let networkClient: NetworkClient
    private var isUpdatingOrder = false

    // MARK: - Initialization

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    // MARK: - Public Methods

    func loadOrder() async throws -> Order {
        try await networkClient.send(request: OrderRequest())
    }

    func updateOrder(nftIDs: [String]) async throws -> Order {
        try await performUpdate {
            try await saveOrder(nftIDs: nftIDs)
        }
    }

    func setInCart(nftID: String, isInCart: Bool) async throws -> Order {
        try await performUpdate {
            let order = try await loadOrder()
            guard order.nfts.contains(nftID) != isInCart else { return order }
            let nftIDs = isInCart ? order.nfts + [nftID] : order.nfts.filter { $0 != nftID }
            return try await saveOrder(nftIDs: nftIDs)
        }
    }

    func payOrder(currencyID: String) async throws -> PaymentResponse {
        try await networkClient.send(request: PaymentRequest(currencyID: currencyID))
    }

    // MARK: - Private Methods

    private func performUpdate(_ operation: () async throws -> Order) async throws -> Order {
        guard !isUpdatingOrder else { throw OrderServiceError.updateInProgress }
        isUpdatingOrder = true
        defer { isUpdatingOrder = false }
        return try await operation()
    }

    private func saveOrder(nftIDs: [String]) async throws -> Order {
        try Task.checkCancellation()
        return try await networkClient.send(request: OrderRequest(nftIDs: nftIDs))
    }
}
