import Foundation

@Observable
@MainActor
final class ServicesAssembly {

    private let networkClient: NetworkClient
    private let nftStorage: NftStorage

    let usersService: UsersService
    let profileService: ProfileServiceProtocol
    let nftProfileService: ProfileService
    let orderService: OrderServiceProtocol

    let nftActionStore: NftActionStore

    init(
        networkClient: NetworkClient,
        nftStorage: NftStorage
    ) {
        self.networkClient = networkClient
        self.nftStorage = nftStorage
        
        let usersService = UsersService(networkClient: networkClient)
        
        let profileService = UserProfileService(networkClient: networkClient)
        let nftProfileService = ProfileServiceImpl(networkClient: networkClient)

        let orderService = OrderService(networkClient: networkClient)

        self.usersService = usersService
        self.profileService = profileService
        self.nftProfileService = nftProfileService
        self.orderService = orderService

        self.nftActionStore = NftActionStore(
            orderService: orderService,
            profileService: nftProfileService
        )
    }

    var nftService: NftService {
        NftServiceImpl(
            networkClient: networkClient,
            storage: nftStorage
        )
    }

    var catalogService: CatalogService {
        CatalogServiceImpl(
            networkClient: networkClient,
            storage: nftStorage
        )
    }

    var cartService: CartService {
        CartServiceImpl(orderService: orderService, nftService: nftService)
    }

    var currencyService: CurrencyService {
        CurrencyServiceImpl(networkClient: networkClient)
    }
}
