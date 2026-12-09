import SwiftUI

struct CartView: View {

    let viewModel: CartViewModel
    let onPayTap: () -> Void

    @AppStorage("Cart.sortOption") private var sortOption: CartViewModel.SortOption = .name
    @State private var isSortSheetPresented = false
    @State private var nftPendingRemoval: Nft?
    @State private var nftToRemove: Nft?
    @State private var showRemovalError = false

    var body: some View {
        content
            .task {
                await viewModel.loadCart()
            }
            .sheet(isPresented: $isSortSheetPresented) {
                sortSheet
                    .presentationDetents([.height(240)])
                    .presentationDragIndicator(.hidden)
            }
            .fullScreenCover(item: $nftPendingRemoval, onDismiss: removeConfirmedNft) { nft in
                removalConfirmation(for: nft)
                    .presentationBackground(.clear)
            }
            .alert("Error.network", isPresented: $showRemovalError) {
                Button("Error.repeat", action: removeConfirmedNft)
                Button("Cart.remove.cancel", role: .cancel) { nftToRemove = nil }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .loaded:
            nftList
        case .empty:
            Text("Cart.empty")
                .font(.bodyBold)
                .foregroundStyle(Color.ypBlack)
        case .error:
            errorView
        }
    }

    private var nftList: some View {
        List(viewModel.sortedNfts(by: sortOption), id: \.id) { nft in
            CartNftCell(nft: nft) { nftPendingRemoval = nft }
                .disabled(viewModel.isLoadingCart || viewModel.isRemovingNft)
                .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .safeAreaInset(edge: .top, alignment: .trailing, spacing: 0) {
            sortButton
                .padding(.trailing, 6)
        }
        .safeAreaInset(edge: .bottom) {
            CartPaymentPanel(
                nftCount: viewModel.nftCount,
                totalPrice: viewModel.totalPrice,
                onPayTap: onPayTap
            )
        }
    }

    private func removalConfirmation(for nft: Nft) -> some View {
        VStack(spacing: 12) {
            AsyncImage(url: nft.imagesURL.first) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.ypLightGray
            }
            .frame(width: 108, height: 108)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text("Cart.remove.confirmation")
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(Color.ypBlack)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 200)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 8) {
                removalButton("Cart.remove.confirm", color: .redUniversal, role: .destructive) {
                    nftToRemove = nft
                    nftPendingRemoval = nil
                }
                removalButton("Cart.remove.return", color: .whiteUniversal, role: .cancel) {
                    nftPendingRemoval = nil
                }
            }
            .frame(maxWidth: 260)
            .padding(.top, 8)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial, ignoresSafeAreaEdges: .all)
    }

    private func removalButton(
        _ title: LocalizedStringKey,
        color: Color,
        role: ButtonRole,
        action: @escaping () -> Void
    ) -> some View {
        Button(role: role, action: action) {
            Text(title)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Color.blackUniversal, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func removeConfirmedNft() {
        guard let nftToRemove else { return }
        Task {
            do {
                try await viewModel.removeNft(id: nftToRemove.id)
                self.nftToRemove = nil
            } catch {
                showRemovalError = true
            }
        }
    }

    private var sortButton: some View {
        Button {
            isSortSheetPresented = true
        } label: {
            Image(.sort)
                .renderingMode(.template)
                .foregroundStyle(Color.ypBlack)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Cart.sort.title"))
    }

    private var sortSheet: some View {
        VStack(spacing: 8) {
            VStack(spacing: 0) {
                Text("Cart.sort.title")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
                    .accessibilityAddTraits(.isHeader)

                Divider()
                sortOptionButton("Cart.sort.price", option: .price)

                Divider()
                sortOptionButton("Cart.sort.rating", option: .rating)

                Divider()
                sortOptionButton("Cart.sort.name", option: .name)
            }
            .background(.background, in: RoundedRectangle(cornerRadius: 12))

            Button {
                isSortSheetPresented = false
            } label: {
                Text("Cart.sort.close")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
            .background(.background, in: RoundedRectangle(cornerRadius: 12))
        }
        .padding(.horizontal, 12)
        .frame(maxHeight: .infinity)
        .presentationBackground(.regularMaterial)
    }

    private func sortOptionButton(
        _ title: LocalizedStringKey,
        option: CartViewModel.SortOption
    ) -> some View {
        Button {
            sortOption = option
            isSortSheetPresented = false
        } label: {
            Text(title)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color.accentColor)
    }

    private var errorView: some View {
        VStack(spacing: 16) {
            Text("Error.network")
                .font(.bodyRegular)
                .foregroundStyle(Color.ypBlack)

            Button("Error.repeat") {
                Task {
                    await viewModel.loadCart()
                }
            }
            .font(.bodyBold)
        }
    }
}
