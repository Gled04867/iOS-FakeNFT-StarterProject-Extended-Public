import Foundation

@Observable
@MainActor
final class ServicesAssembly {

    private let networkClient: NetworkClient
    private let nftStorage: NftStorage
    let usersService: UsersService
    let profileService: ProfileService
    let orderService: OrderServiceProtocol

    init(
        networkClient: NetworkClient,
        nftStorage: NftStorage
    ) {
        self.networkClient = networkClient
        self.nftStorage = nftStorage
        
        self.usersService = UsersService(networkClient: networkClient)
        self.profileService = ProfileServiceImpl(networkClient: networkClient)
        self.orderService = OrderService(networkClient: networkClient)
    }


    var nftService: NftService {
        NftServiceImpl(
            networkClient: networkClient,
            storage: nftStorage
        )
    }
 /*   var profileService: ProfileServiceProtocol {
            ProfileService(networkClient: networkClient)
        }*/
}
