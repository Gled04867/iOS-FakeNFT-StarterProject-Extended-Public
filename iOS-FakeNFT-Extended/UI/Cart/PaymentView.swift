import SwiftUI

struct PaymentView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isPaymentErrorPresented = false
    @State private var isTermsPresented = false
    
    let viewModel: PaymentViewModel
    let onCartCleared: () -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    var body: some View {
        Group {
            switch viewModel.paymentState {
            case .succeeded:
                PaymentSuccessView {
                    onCartCleared()
                    dismiss()
                }

            case .cartCleanupFailed:
                VStack(spacing: 16) {
                    Text("Payment.clearCart.error")
                        .multilineTextAlignment(.center)

                    Button("Error.repeat") {
                        Task { await viewModel.retryCartCleanup() }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            default:
                VStack(spacing: 0) {
                    content
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    paymentPanel
                }
            }
        }
        .background(Color.ypWhite)
        .navigationTitle(Text("Payment.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(
            viewModel.paymentState == .processing
                || viewModel.paymentState == .cartCleanupFailed
        )
        .toolbar(
            viewModel.paymentState == .succeeded ? .hidden : .visible,
            for: .navigationBar
        )
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $isTermsPresented) {
            NavigationStack {
                PaymentTermsWebView()
                    .navigationTitle(Text("Payment.terms.title"))
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Payment.terms.close") {
                                isTermsPresented = false
                            }
                        }
                    }
            }
        }
        .alert("Payment.error.title", isPresented: $isPaymentErrorPresented) {
            Button("Payment.error.cancel", role: .cancel) {}

            Button("Error.repeat", action: submitPayment)
        }
        .task {
            if viewModel.state == .idle {
                await viewModel.loadCurrencies()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()

        case .loaded:
            ScrollView {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(viewModel.currencies) { currency in
                        currencyCell(currency)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }

        case .empty:
            Text("Payment.empty")

        case .error:
            VStack(spacing: 16) {
                Text("Error.network")
                Button("Error.repeat") {
                    Task { await viewModel.loadCurrencies() }
                }
            }
        }
    }

    private func currencyCell(_ currency: Currency) -> some View {
        let isSelected = viewModel.selectedCurrencyID == currency.id
        let shape = RoundedRectangle(cornerRadius: 12)

        return Button {
            viewModel.selectCurrency(id: currency.id)
        } label: {
            HStack(spacing: 4) {
                AsyncImage(url: currency.imageURL) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Color.blackUniversal
                }
                .frame(width: 36, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 6))

                VStack(alignment: .leading, spacing: 2) {
                    Text(currency.title.replacingOccurrences(of: "_", with: " "))
                        .foregroundStyle(Color.ypBlack)
                    Text(ticker(for: currency))
                        .foregroundStyle(Color.greenUniversal)
                }
                .font(.system(size: 13))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.ypLightGray, in: shape)
            .overlay {
                if isSelected {
                    shape.strokeBorder(Color.ypBlack, lineWidth: 1)
                }
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .disabled(viewModel.paymentState == .processing || viewModel.paymentState == .succeeded)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func ticker(for currency: Currency) -> String {
        switch currency.name.uppercased() {
        case "BITCOIN": "BTC"
        case "DOGECOIN": "DOGE"
        case "ETHEREUM": "ETH"
        default: currency.name
        }
    }

    private var paymentPanel: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Payment.terms.notice")
                .foregroundStyle(Color.ypBlack)

            Button {
                isTermsPresented = true
            } label: {
                Text("Payment.terms.link")
                    .foregroundStyle(Color.blueUniversal)
            }
            .buttonStyle(.plain)
            .disabled(viewModel.paymentState == .processing)

            Button(action: submitPayment) {
                Group {
                    if viewModel.paymentState == .processing {
                        ProgressView()
                            .tint(Color.whiteUniversal)
                    } else {
                        Text("Payment.pay")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color.whiteUniversal)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(
                    Color.blackUniversal,
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .opacity(viewModel.canPay || viewModel.paymentState == .processing ? 1 : 0.6)
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canPay)
            .accessibilityLabel(Text("Payment.pay"))
            .padding(.top, 14)
        }
        .font(.system(size: 13))
        .padding(16)
        .background(Color.ypLightGray, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private func submitPayment() {
        guard viewModel.canPay else { return }

        Task {
            await viewModel.pay()

            switch viewModel.paymentState {
            case .rejected, .failed:
                isPaymentErrorPresented = true
            default:
                break
            }
        }
    }
}

#Preview {
    let services = ServicesAssembly(
        networkClient: DefaultNetworkClient(),
        nftStorage: NftStorageImpl()
    )

    NavigationStack {
        PaymentView(
            viewModel: PaymentViewModel(
                currencyService: services.currencyService,
                orderService: services.orderService
            ),
            onCartCleared: {}
        )
    }
}
