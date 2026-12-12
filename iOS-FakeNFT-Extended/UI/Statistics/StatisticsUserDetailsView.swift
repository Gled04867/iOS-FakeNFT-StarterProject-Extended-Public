import SwiftUI

@MainActor
struct StatisticsUserDetailsView: View {
    @State private var viewModel: StatisticsUserDetailsViewModel
    @State private var retryCount = 0
    @State private var isWebViewLoading = false
    @State private var webViewError: String?
    @ScaledMetric(relativeTo: .title2) private var avatarSize = 70.0
    private let nftService: NftService
    private let orderService: OrderServiceProtocol
    private let nftActionStore: NftActionStore

    init(
        userID: String,
        usersService: UsersService,
        nftService: NftService,
        orderService: OrderServiceProtocol,
        nftActionStore: NftActionStore
    ) {
        self.nftService = nftService
        self.orderService = orderService
        self.nftActionStore = nftActionStore
        _viewModel = State(initialValue: StatisticsUserDetailsViewModel(userID: userID, usersService: usersService))
    }

    var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
            .task(id: retryCount) {
                await viewModel.load()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .loaded(let user):
            profile(for: user)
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

    private func profile(for user: StatisticsUser) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 16) {
                    StatisticsAvatarView(avatar: user.avatar, size: avatarSize)
                    Text(verbatim: user.name)
                        .font(.title2.bold())
                        .tracking(0.35)
                }

                if let description = user.description, !description.isEmpty {
                    Text(verbatim: description)
                        .font(.footnote)
                }

                if let website = user.websiteURL {
                    websiteLink(to: website)
                        .padding(.top, 8)
                        .padding(.bottom, 36)
                }

                NavigationLink {
                    StatisticsCollectionView(
                        collectionNFTIDs: user.nfts,
                        nftService: nftService,
                        orderService: orderService,
                        nftActionStore: nftActionStore
                    )
                } label: {
                    HStack {
                        Text("Statistics.user.collection \(user.nfts.count)")
                            .font(.body.bold())
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.forward")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
    }

    private func websiteLink(to url: URL) -> some View {
        NavigationLink {
            WebView(
                isLoading: $isWebViewLoading,
                loadingError: $webViewError,
                url: url
            )
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.hidden, for: .tabBar)
        } label: {
            Text("Statistics.user.website")
                .font(.subheadline)
                .tracking(-0.24)
                .foregroundStyle(Color(.ypBlack))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 40)
                .contentShape(.rect(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color(.ypBlack), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
#Preview("Карточка пользователя") {
    let networkClient = StatisticsPreviewClient()
    let orderService = OrderService(networkClient: networkClient)
    let profileService = ProfileServiceImpl(networkClient: networkClient)

    let nftActionStore = NftActionStore(
        orderService: orderService,
        profileService: profileService
    )

    NavigationStack {
        StatisticsUserDetailsView(
            userID: "1",
            usersService: UsersService(networkClient: networkClient),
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
