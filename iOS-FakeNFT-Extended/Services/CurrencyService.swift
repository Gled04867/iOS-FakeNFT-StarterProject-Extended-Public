protocol CurrencyService: Sendable {
    func loadCurrencies() async throws -> [Currency]
}

actor CurrencyServiceImpl: CurrencyService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func loadCurrencies() async throws -> [Currency] {
        try await networkClient.send(request: CurrenciesRequest())
    }
}
