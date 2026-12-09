import SwiftUI

struct TabBarView: View {
    @Environment(ServicesAssembly.self) private var servicesAssembly

    var body: some View {
        TabView {
            NavigationStack {
                ProfileView(services: servicesAssembly)
            }
            .tabItem {
                Label(
                    NSLocalizedString("Tab.profile", comment: "Профиль"),
                    image: "profile_No_Active"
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