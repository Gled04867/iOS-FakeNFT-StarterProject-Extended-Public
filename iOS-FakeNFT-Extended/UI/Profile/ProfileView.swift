//
//  ProfileView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 18.11.2026.
//
/*import SwiftUI

enum ProfileDestination: Identifiable {
    case myNft
    case favorites
    case editProfile
    
    var id: Int {
        switch self {
        case .myNft: return 1
        case .favorites: return 2
        case .editProfile: return 3
        }
    }
}

struct ProfileView: View {
    @State private var activeDestination: ProfileDestination?
    
    @StateObject var viewModel: ProfileViewModel
    let services: ServicesAssembly
    
    init(services: ServicesAssembly) {
        self.services = services
        _viewModel = StateObject(wrappedValue: ProfileViewModel(services: services))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                
                HStack {
                    Spacer()
                    Button {
                        viewModel.openEditScreen()
                        activeDestination = .editProfile
                    } label: {
                        Image("update")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 42, height: 42)
                    }
                    .frame(width: 42, height: 42)
                }
                
                HStack(spacing: 16) {
                    if let avatarUrlString = viewModel.profile?.avatar,
                       let url = URL(string: avatarUrlString) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 1))
                    } else {
                        Image("avatar")
                            .resizable()
                            .frame(width: 72, height: 72)
                            .clipShape(Circle())
                            .foregroundColor(.gray.opacity(0.5))
                    }
                    
                    Text(viewModel.profile?.name ?? "Загрузка...")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text(viewModel.profile?.description ?? "")
                        .font(.system(size: 13))
                        .foregroundColor(.black)
                    
                    if let url = viewModel.websiteURL {
                        NavigationLink(
                            destination: AuthorWebsiteView(url: url)
                        ) {
                            Text(viewModel.profile?.website ?? "")
                                .font(.subheadline)
                                .foregroundStyle(.blueUniversal)
                        }
                    } else {
                        Text(viewModel.profile?.website ?? "")
                            .font(.subheadline)
                            .foregroundColor(.blueUniversal)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(spacing: 0) {
                    Button {
                        activeDestination = .myNft
                    } label: {
                        ProfileMenuRow(title: "Мои NFT", count: viewModel.nftCount)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        activeDestination = .favorites
                    } label: {
                        ProfileMenuRow(title: "Избранные NFT", count: viewModel.profile?.likes.count ?? 0)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .task {
                await viewModel.loadProfile()
            }
            .fullScreenCover(item: $activeDestination) { destination in
                switch destination {
                case .myNft:
                    if let nftIds = viewModel.profile?.nfts {
                        MyNftView(myNftIds: nftIds, services: services)
                    } else {
                        Text("Нет NFT")
                    }
                case .favorites:
                    FavoritesNftView(favoriteIds: viewModel.profile?.likes ?? [], services: services)
                case .editProfile:
                    if let profile = viewModel.profile {
                        EditProfileView(
                            profile: profile,
                            services: services,
                            onSaveSuccess: { updatedProfile in
                                viewModel.profile = updatedProfile
                                viewModel.isEditing = false
                            }
                        )
                    }
                }
            }
        }
    }
}
*/
import SwiftUI

enum ProfileDestination: Identifiable {
    case myNft
    case favorites
    case editProfile
    
    var id: Int {
        switch self {
        case .myNft: return 1
        case .favorites: return 2
        case .editProfile: return 3
        }
    }
}

struct ProfileView: View {
    @State private var activeDestination: ProfileDestination?
    @StateObject var viewModel: ProfileViewModel
    let services: ServicesAssembly

    init(services: ServicesAssembly) {
        self.services = services
        _viewModel = StateObject(wrappedValue: ProfileViewModel(services: services))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button {
                        viewModel.openEditScreen()
                        activeDestination = .editProfile
                    } label: {
                        Image("update")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 42, height: 42)
                    }
                    .frame(width: 42, height: 42)
                }

                HStack(spacing: 16) {
                    if let avatarUrlString = viewModel.profile?.avatar,
                       let url = URL(string: avatarUrlString) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 1))
                    } else {
                        Image("avatar")
                            .resizable()
                            .frame(width: 72, height: 72)
                            .clipShape(Circle())
                            .foregroundColor(.gray.opacity(0.5))
                    }

                    Text(viewModel.profile?.name ?? "Загрузка...")
                        .font(.title3)
                        .fontWeight(.semibold)

                    Spacer()
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text(viewModel.profile?.description ?? "")
                        .font(.system(size: 13))
                        .foregroundColor(.ypBlack)

                    if let url = viewModel.websiteURL {
                        NavigationLink(destination: AuthorWebsiteView(url: url)) {
                            Text(viewModel.profile?.website ?? "")
                                .font(.subheadline)
                                .foregroundStyle(.blueUniversal)
                        }
                    } else {
                        Text(viewModel.profile?.website ?? "")
                            .font(.subheadline)
                            .foregroundStyle(.blueUniversal)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 0) {
                    Button {
                        activeDestination = .myNft
                    } label: {
                        ProfileMenuRow(title: "Мои NFT", count: viewModel.nftCount)
                    }
                    .buttonStyle(.plain)

                    Button {
                        activeDestination = .favorites
                    } label: {
                        ProfileMenuRow(
                            title: "Избранные NFT",
                            count: services.nftActionStore.favoriteIDs.count
                        )
                    }
                    .buttonStyle(.plain)
                }

                Spacer()
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .task {
                await services.nftActionStore.load()
                await viewModel.loadProfile()
            }
            .fullScreenCover(item: $activeDestination) { destination in
                switch destination {
                case .myNft:
                    if let nftIds = viewModel.profile?.nfts {
                        MyNftView(myNftIds: nftIds, services: services)
                    } else {
                        Text("Нет NFT")
                    }
                case .favorites:
                    FavoritesNftView(services: services)
                case .editProfile:
                    if let profile = viewModel.profile {
                        EditProfileView(
                            profile: profile,
                            services: services,
                            onSaveSuccess: { updatedProfile in
                                viewModel.profile = updatedProfile
                                viewModel.isEditing = false
                            }
                        )
                    }
                }
            }
        }
    }
}
