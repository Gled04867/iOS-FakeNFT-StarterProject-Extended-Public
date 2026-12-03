//
//  CollectionView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 19.11.2026.
//

import SwiftUI

struct CollectionView: View {
    @Environment(ServicesAssembly.self) private var service
    @State private var viewModel: CollectionViewModel?
    @State private var isErrorAlertPresented = false
    @State private var alertError: CatalogError?
    let collection: NftCollection

    private let columns: [GridItem] = [.init(.adaptive(minimum: 108), spacing: 10)]
    private var currentError: CatalogError? {
        service.nftActionStore.error ?? viewModel?.error
    }

    var body: some View {
        ZStack {
            Group {
                if let viewModel,
                   viewModel.isLoading,
                   viewModel.nfts.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let viewModel {
                    ScrollView {
                        VStack {
                            AsyncImage(url: viewModel.collection.coverURL) { phase in
                                if let image = phase.image {
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } else if phase.error != nil {
                                    Image(systemName: SystemImage.photo)
                                        .resizable()
                                        .scaledToFit()
                                        .foregroundStyle(.blackUniversal)
                                        .padding(40)
                                } else {
                                    ProgressView()
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 310)
                            .background(.backgroundUniversal)
                            .clipShape(
                                UnevenRoundedRectangle(
                                    bottomLeadingRadius: 12,
                                    bottomTrailingRadius: 12
                                )
                            )
                            .padding(.bottom, 8)
                            
                            VStack(alignment: .leading) {
                                Text("\(viewModel.collection.name.prefix(1).uppercased() + viewModel.collection.name.dropFirst())")
                                    .font(.headline3)
                                    .padding(.vertical, 8)
                                    .padding(.bottom, 5)
                                
                                HStack(spacing: 4) {
                                    Text("Collection.author")
                                        .font(.caption2)
                                    
                                    NavigationLink(
                                        destination: AuthorWebsiteView(
                                            url: viewModel.collection.website
                                        )
                                    ) {
                                        Text(viewModel.collection.author)
                                            .font(.caption1)
                                            .foregroundStyle(.blueUniversal)
                                    }
                                }
                                .padding(.bottom, 4)
                                
                                Text(viewModel.collection.description.prefix(1).uppercased() + viewModel.collection.description.dropFirst())
                                    .font(.caption2)
                                    .padding(.bottom, 24)
                                
                                if viewModel.isLoading {
                                    ProgressView()
                                        .frame(maxWidth: .infinity)
                                } else if viewModel.nfts.isEmpty && viewModel.error == nil {
                                    Text("Nfts.empty")
                                        .font(.caption1)
                                        .frame(maxWidth: .infinity)
                                } else {
                                    LazyVGrid(columns: columns, spacing: 8) {
                                        ForEach(
                                            viewModel.nfts.uniqued(by: \.id),
                                            id: \.id
                                        ) { nft in
                                            NftCell(nft: nft)
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                        }
                    }
                    .toolbarBackground(.hidden, for: .navigationBar)
                    .toolbar(.hidden, for: .tabBar)
                    .ignoresSafeArea(edges: .top)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .task {
            await service.nftActionStore.load()
            
            if viewModel == nil {
                viewModel = CollectionViewModel(
                    collection: collection,
                    nftService: service.nftService
                )
                await viewModel?.loadCollectionData()
            }
        }
        .alert(
            "Loading.error",
            isPresented: $isErrorAlertPresented
        ) {
            Button("Repeat.word") {
                let shouldRetryStore = service.nftActionStore.error != nil
                let shouldRetryCollection = viewModel?.error != nil

                Task {
                    if shouldRetryStore && shouldRetryCollection,
                       let viewModel {
                        await withTaskGroup(of: Void.self) { group in
                            group.addTask {
                                await service.nftActionStore.retryLastAction()
                            }

                            group.addTask {
                                await viewModel.retryLoading()
                            }
                        }
                    } else if shouldRetryStore {
                        await service.nftActionStore.retryLastAction()
                    } else if shouldRetryCollection {
                        await viewModel?.retryLoading()
                    }

                    alertError = nil
                    isErrorAlertPresented = false
                }
            }

            Button("Cancel.word", role: .cancel) {
                service.nftActionStore.clearError()
                viewModel?.clearError()
                alertError = nil
            }
        } message: {
            Text(
                alertError?.localizedDescription
                ?? NSLocalizedString("Error.unknown", comment: "")
            )
        }
        .onChange(of: currentError != nil) { _, hasError in
            if hasError, !isErrorAlertPresented {
                alertError = currentError
                isErrorAlertPresented = true
            }
        }
    }
}
