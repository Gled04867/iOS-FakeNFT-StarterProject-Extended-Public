import SwiftUI

@MainActor
struct StatisticsCollectionView: View {
    @State private var viewModel: StatisticsCollectionViewModel
    @State private var retryCount = 0

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: 3)
    private let nftActionStore: NftActionStore

    init(
        collectionNFTIDs: [String],
        nftService: NftService,
        orderService: OrderServiceProtocol,
        nftActionStore: NftActionStore
    ) {
        self.nftActionStore = nftActionStore
        _viewModel = State(initialValue: StatisticsCollectionViewModel(
            collectionNFTIDs: collectionNFTIDs,
            nftService: nftService,
            orderService: orderService,
            nftActionStore: nftActionStore
        ))
    }

    var body: some View {
        content
            .navigationTitle("Statistics.collection.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
            .task(id: retryCount) {
                await viewModel.load()
            }
            .alert(
                "Statistics.collection.updateError",
                isPresented: showsUpdateError,
                presenting: viewModel.failedUpdate
            ) { update in
                Button("Error.cancel", role: .cancel) {}
                Button("Error.repeat") { Task { await viewModel.performUpdate(update) } }
            }
    }

    private var showsUpdateError: Binding<Bool> {
        Binding(
            get: { viewModel.failedUpdate != nil },
            set: { isPresented in
                if !isPresented { viewModel.dismissUpdateError() }
            }
        )
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .controlSize(.large)
                .frame(width: 82, height: 82)
                .background(Color(.ypLightGray), in: .rect(cornerRadius: 8))
        case .loaded(let nfts) where nfts.isEmpty:
            ContentUnavailableView("Statistics.collection.empty", systemImage: "square.grid.3x3")
        case .loaded(let nfts):
            ScrollView {
                LazyVGrid(columns: columns, alignment: .leading, spacing: 28) {
                    ForEach(nfts.indices, id: \.self) { index in
                        let nft = nfts[index]
                        StatisticsNftCard(
                            nft: nft,
                            isFavorite: viewModel.favoriteNFTIDs.contains(nft.id),
                            isInCart: viewModel.cartNFTIDs.contains(nft.id),
                            pendingUpdate: viewModel.pendingUpdate,
                            onFavoriteTap: { Task { await viewModel.toggleFavorite(nftID: nft.id) } },
                            onCartTap: { Task { await viewModel.toggleCart(nftID: nft.id) } }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
        case .failed:
            ContentUnavailableView {
                Label("Error.title", systemImage: "exclamationmark.circle")
            } description: {
                Text("Statistics.loadError")
            } actions: {
                Button("Error.repeat") { retryCount += 1 }
            }
        }
    }
}

private struct StatisticsNftCard: View {
    let nft: Nft
    let isFavorite: Bool
    let isInCart: Bool
    let pendingUpdate: StatisticsCollectionUpdate?
    let onFavoriteTap: () -> Void
    let onCartTap: () -> Void
    @ScaledMetric(relativeTo: .caption2) private var priceSize = 10.0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color(.ypLightGray)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    AsyncImage(url: nft.imagesURL.first) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                        } else {
                            Image(systemName: "photo")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .clipShape(.rect(cornerRadius: 12))
                .overlay(alignment: .topTrailing) {
                    favoriteButton
                }

            VStack(alignment: .leading, spacing: 4) {
                let rating = nft.rating
                HStack(spacing: 2) {
                    ForEach(0..<5) { index in
                        Image(.star)
                            .resizable()
                            .frame(width: 12, height: 12)
                            .foregroundStyle(index < rating ? Color(.yellowUniversal) : Color(.ypLightGray))
                    }
                }

                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(verbatim: nft.name)
                            .font(.body.bold())
                            .lineLimit(2)


                        let amount = nft.price.formatted(.number.precision(.fractionLength(2)))
                        Text("Statistics.collection.price \(amount)")
                            .font(.system(size: priceSize, weight: .medium))
                            .tracking(-0.24)

                    }
                    .frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)

                    cartButton
                }
            }
        }
        .foregroundStyle(Color(.ypBlack))
        .disabled(pendingUpdate != nil)
    }

    private var favoriteButton: some View {
        Button(action: onFavoriteTap) {
            Label {
                Text(isFavorite ? "Statistics.collection.favorite.remove" : "Statistics.collection.favorite.add")
            } icon: {
                if case .favorite(let nftID, _) = pendingUpdate, nftID == nft.id {
                    ProgressView().controlSize(.small)
                } else {
                    Image(.like)
                }
            }
            .labelStyle(.iconOnly)
            .foregroundStyle(isFavorite ? Color(.redUniversal) : Color(.whiteUniversal))
            .frame(width: 42, height: 42)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var cartButton: some View {
        Button(action: onCartTap) {
            Label {
                Text(isInCart ? "Statistics.collection.cart.remove" : "Statistics.collection.cart.add")
            } icon: {
                if case .cart(let nftID, _) = pendingUpdate, nftID == nft.id {
                    ProgressView().controlSize(.small)
                } else {
                    Image(isInCart ? .cartRemove : .cartAdd)
                }
            }
            .labelStyle(.iconOnly)
            .frame(width: 40, height: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
#Preview("Коллекция NFT") {
    let networkClient = StatisticsPreviewClient()
    let orderService = OrderService(networkClient: networkClient)
    let profileService = ProfileServiceImpl(networkClient: networkClient)

    let nftActionStore = NftActionStore(
        orderService: orderService,
        profileService: profileService
    )

    NavigationStack {
        StatisticsCollectionView(
            collectionNFTIDs: ["1", "2", "3", "4", "5"],
            nftService: NftServiceImpl(
                networkClient: networkClient,
                storage: NftStorageImpl()
            ),
            orderService: orderService,
            nftActionStore: nftActionStore
        )
    }
}
#endif
