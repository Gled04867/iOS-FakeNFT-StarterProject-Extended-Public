import SwiftUI

struct TabBarView: View {
<<<<<<< HEAD
    
    let services: ServicesAssembly
    
=======
    @Environment(ServicesAssembly.self) private var servicesAssembly

>>>>>>> e51f9c1fcb5e7b6290fb927a5a367a3667febe61
    var body: some View {
        TabView {
            NavigationStack {
                ProfileView(services: services)
            }
            .tabItem {
                Label(
                    NSLocalizedString("Профиль", comment: ""),
                    image: "profile_No_Active"
                )
            }
            
            TestCatalogView()
                .tabItem {
                    Label(
                        NSLocalizedString("Каталог", comment: ""),
                        systemImage: "square.stack.3d.up.fill"
                    )
                }
<<<<<<< HEAD
=======
                .backgroundStyle(.background)

            StatisticsView(
                usersService: servicesAssembly.usersService,
                nftService: servicesAssembly.nftService,
                profileService: servicesAssembly.profileService,
                orderService: servicesAssembly.orderService
            )
                .tabItem {
                    Label {
                        Text("Tab.statistics")
                    } icon: {
                        Image(.statisticsTab).renderingMode(.template)
                    }
                }
>>>>>>> e51f9c1fcb5e7b6290fb927a5a367a3667febe61
        }
        .backgroundStyle(.background)
    }
}
