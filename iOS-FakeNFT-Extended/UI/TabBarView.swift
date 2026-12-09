import SwiftUI

struct TabBarView: View {
    @Environment(ServicesAssembly.self) private var servicesAssembly

    var body: some View {
        TabView {
            ProfileView(services: servicesAssembly)
                .tabItem {
                    Label(
                        NSLocalizedString("Tab.profile", comment: "Профиль"),
<<<<<<< HEAD
                        systemImage:"person.crop.circle.fill"
=======
                        systemImage: "person.crop.circle.fill"
>>>>>>> 44940883a24a2023e3733ddfc819f7b7311a3825
                    )
                }

            CatalogTabView()
                .tabItem {
                    Label(
                        NSLocalizedString("Tab.catalog", comment: ""),
                        systemImage: SystemImage.squareStack3dUpFill
                    )
                }
                .backgroundStyle(.background)

            CartTabView()
                .tabItem {
                    Label("Tab.cart", systemImage: "bag.fill")
                }
                .backgroundStyle(.background)

            StatisticsView(
                usersService: servicesAssembly.usersService,
                nftService: servicesAssembly.nftService,
                profileService: servicesAssembly.nftProfileService,
                orderService: servicesAssembly.orderService
            )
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

// MARK: - CatalogTabView

struct CatalogTabView: View {
    @Environment(ServicesAssembly.self) private var service
    @State private var viewModel: CatalogViewModel?

    var body: some View {
        Group {
            if let viewModel {
                CatalogView(viewModel: viewModel)
            } else {
                ProgressView()
            }
        }
        .task {
            if viewModel == nil {
                viewModel = CatalogViewModel(catalogService: service.catalogService)
            }
        }
    }
}
