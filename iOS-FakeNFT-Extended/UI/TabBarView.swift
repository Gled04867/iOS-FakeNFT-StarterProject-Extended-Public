import SwiftUI

struct TabBarView: View {
    
    let services: ServicesAssembly
    

    @Environment(ServicesAssembly.self) private var servicesAssembly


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
                .backgroundStyle(.background)

           /* StatisticsView(
                usersService: servicesAssembly.usersService,
                nftService: servicesAssembly.nftService,
                profileService: servicesAssembly.profileService,
                orderService: servicesAssembly.orderService
            )*/
                .tabItem {
                    Label {
                        Text("Tab.statistics")
                    } icon: {
                        Image(.statisticsTab).renderingMode(.template)
                    }
                }
        }
        .backgroundStyle(.background)
    }
}
