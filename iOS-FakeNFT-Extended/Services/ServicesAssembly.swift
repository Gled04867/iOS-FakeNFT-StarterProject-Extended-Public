import Foundation

@Observable
@MainActor
final class ServicesAssembly {

    private let networkClient: NetworkClient
    private let nftStorage: NftStorage

    let nftActionStore: NftActionStore

    init(
        networkClient: NetworkClient,
        nftStorage: NftStorage
    ) {
        self.networkClient = networkClient
        self.nftStorage = nftStorage
        self.nftActionStore = NftActionStore(
            orderService: OrderServiceImpl(networkClient: networkClient),
            profileService: ProfileServiceImpl(networkClient: networkClient)
        )
    }

    var nftService: NftService {
        NftServiceImpl(
            networkClient: networkClient,
            storage: nftStorage
        )
    }

    var catalogService: CatalogService {
        CatalogServiceImpl(networkClient: networkClient, storage: nftStorage)
    }

    var orderService: OrderService {
        OrderServiceImpl(networkClient: networkClient)
    }

    var profileService: ProfileService {
        ProfileServiceImpl(networkClient: networkClient)
    }
}
