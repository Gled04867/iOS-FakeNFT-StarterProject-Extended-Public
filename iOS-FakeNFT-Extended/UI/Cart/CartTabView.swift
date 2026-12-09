import SwiftUI

struct CartTabView: View {
    @Environment(ServicesAssembly.self) private var services
    @State private var viewModel: CartViewModel?
    @State private var paymentViewModel: PaymentViewModel?
    @State private var isPaymentPresented = false

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    CartView(viewModel: viewModel, onPayTap: openPayment)
                } else {
                    ProgressView()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $isPaymentPresented) {
                if let paymentViewModel {
                    PaymentView(viewModel: paymentViewModel) {
                        viewModel?.applyClearedOrder()
                    }
                }
            }
        }
        .task {
            if viewModel == nil {
                viewModel = CartViewModel(
                    cartService: services.cartService,
                    onCartChange: services.nftActionStore.syncCartIDs
                )
            }
        }
    }

    private func openPayment() {
        paymentViewModel = PaymentViewModel(
            currencyService: services.currencyService,
            orderService: services.orderService
        )
        isPaymentPresented = true
    }
}
