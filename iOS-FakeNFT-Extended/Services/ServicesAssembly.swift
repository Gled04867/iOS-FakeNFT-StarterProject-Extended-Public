import Foundation

@Observable
@MainActor
final class ServicesAssembly {

    private let networkClient: NetworkClient
    private let nftStorage: NftStorage

    let usersService: UsersService
    let profileService: ProfileServiceProtocol
    let orderService: OrderServiceProtocol

    let nftActionStore: NftActionStore

    init(
        networkClient: NetworkClient,
        nftStorage: NftStorage
    ) {
        self.networkClient = networkClient
        self.nftStorage = nftStorage
        
        let usersService = UsersService(networkClient: networkClient)
        
        let profileService = ProfileService(networkClient: networkClient) 
        
        let orderService = OrderService(networkClient: networkClient)

        self.usersService = usersService
        self.profileService = profileService
        self.orderService = orderService

        self.nftActionStore = NftActionStore(
            orderService: orderService,
            profileService: profileService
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