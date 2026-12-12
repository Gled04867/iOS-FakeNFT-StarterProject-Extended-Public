//
//  FavoritesNftView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 30.11.2026.
//
/*import SwiftUI

struct FavoritesNftView: View {
    @State private var viewModel: FavoritesViewModel
    @Environment(\.dismiss) private var dismiss
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    init(services: ServicesAssembly) {
        _viewModel = State(initialValue: FavoritesViewModel(
            services: services
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Кастомная шапка вместо NavigationStack
            ZStack {
                // Заголовок всегда по центру
                Text("Избранные NFT")
                    .font(.headline)
                    .fontWeight(.bold)
                
                HStack {
                    // Круглая кнопка Назад
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(width: 36, height: 36)
                            .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 1))
                    }
                    
                    Spacer()
                    Color.clear.frame(width: 36, height: 36)
                }
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom, 12)
            
            // Контент
            Group {
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Загрузка...")
                    Spacer()
                } else if let error = viewModel.errorMessage {
                    Spacer()
                    Text(error)
                        .font(.system(size: 16))
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                } else if viewModel.nfts.isEmpty {
                    Spacer()
                    Text("У вас ещё нет избранных NFT")
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.nfts) { nft in
                                FavoriteNftCardView(
                                    nft: nft,
                                    isLiked: viewModel.isLiked(nft.id)
                                ) {
                                    Task {
                                            await viewModel.unlikeNft(nft.id)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 16)
                    }
                }
            }
        }
        .task {
            await viewModel.loadNfts()
        }
    }
}*/
import SwiftUI

struct FavoritesNftView: View {
    @State private var viewModel: FavoritesViewModel
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    init(services: ServicesAssembly) {
        _viewModel = State(initialValue: FavoritesViewModel(
            services: services
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text("Избранные NFT")
                    .font(.headline)
                    .fontWeight(.bold)

                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(width: 36, height: 36)
                            .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 1))
                    }

                    Spacer()
                    Color.clear.frame(width: 36, height: 36)
                }
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Group {
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Загрузка...")
                    Spacer()
                } else if viewModel.nfts.isEmpty {
                    Spacer()
                    Text("У вас ещё нет избранных NFT")
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.nfts) { nft in
                                FavoriteNftCardView(
                                    nft: nft,
                                    isLiked: viewModel.isLiked(nft.id)
                                ) {
                                    Task {
                                        await viewModel.unlikeNft(nft.id)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 16)
                    }
                }
            }
        }
        .task {
            await viewModel.loadNfts()
        }
    }
}
