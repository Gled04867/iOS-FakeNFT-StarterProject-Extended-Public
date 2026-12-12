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
    
    enum PaymentState {
        case idle
        case processing
        case succeeded
        case rejected
        case failed
        case cartCleanupFailed
    }

    private(set) var state: State = .idle
    private(set) var currencies: [Currency] = []
    private(set) var selectedCurrencyID: String?
    private(set) var paymentState: PaymentState = .idle

    var canPay: Bool {
        state == .loaded
            && selectedCurrencyID != nil
            && paymentState != .processing
            && paymentState != .succeeded
            && paymentState != .cartCleanupFailed
    }

    private let currencyService: CurrencyService
    private let orderService: OrderServiceProtocol

    init(currencyService: CurrencyService, orderService: OrderServiceProtocol) {
        self.currencyService = currencyService
        self.orderService = orderService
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
              paymentState != .processing,
              paymentState != .succeeded,
              currencies.contains(where: { $0.id == id }) else { return }

        selectedCurrencyID = id
    }
    
    func pay() async {
        guard canPay, let selectedCurrencyID else { return }

        paymentState = .processing

        do {
            let response = try await orderService.payOrder(currencyID: selectedCurrencyID)
            guard response.success else {
                paymentState = .rejected
                return
            }
        } catch {
            paymentState = .failed
            return
        }

        await clearPaidOrder()
    }

    func retryCartCleanup() async {
        guard paymentState == .cartCleanupFailed else { return }

        paymentState = .processing
        await clearPaidOrder()
    }

    private func clearPaidOrder() async {
        do {
            let order = try await orderService.updateOrder(nftIDs: [])
            paymentState = order.nfts.isEmpty ? .succeeded : .cartCleanupFailed
        } catch {
            paymentState = .cartCleanupFailed
        }
    }
}
