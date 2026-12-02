import Foundation
import Observation

@Observable
@MainActor
final class PaymentViewModel {

    enum State {
        case idle
        case loading
        case loaded
        case empty
        case error
    }

    private(set) var state: State = .idle
    private(set) var currencies: [Currency] = []
    private(set) var selectedCurrencyID: String?

    private let currencyService: CurrencyService

    init(currencyService: CurrencyService) {
        self.currencyService = currencyService
    }

    func loadCurrencies() async {
        guard state != .loading else { return }

        let previousState = state
        state = .loading

        do {
            let loadedCurrencies = try await currencyService.loadCurrencies()
            try Task.checkCancellation()

            currencies = loadedCurrencies
            if let selectedCurrencyID,
               !currencies.contains(where: { $0.id == selectedCurrencyID }) {
                self.selectedCurrencyID = nil
            }

            state = currencies.isEmpty ? .empty : .loaded
        } catch is CancellationError {
            state = previousState
        } catch let error as URLError where error.code == .cancelled {
            state = previousState
        } catch {
            state = .error
        }
    }

    func selectCurrency(id: String) {
        guard state == .loaded,
              currencies.contains(where: { $0.id == id }) else { return }

        selectedCurrencyID = id
    }
}
