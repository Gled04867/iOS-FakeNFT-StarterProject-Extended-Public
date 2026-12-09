//
//   MyNftView..swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 29.11.2026.
//
import SwiftUI

struct MyNftView: View {
    @State private var viewModel: MyNftViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var isSortDialogPresented = false
    
    init(myNftIds: [String], services: ServicesAssembly) {
            _viewModel = State(initialValue: MyNftViewModel(myNftIds: myNftIds, services: services))
        }
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Загрузка NFT...")
                } else if viewModel.nfts.isEmpty {
                    // Заглушка, если NFT нет
                    Text("У вас пока нет NFT")
                        .font(.system(size: 18, weight: .bold))
                } else {
                    // Список карточек
                    List {
                        ForEach(viewModel.nfts) { nft in
                            MyNftCell(nft: nft, isLiked: false) {
                                print("Нажат лайк на \(nft.name)")
                            }
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Мои NFT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.blackDay)
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isSortDialogPresented = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.blackDay)
                    }
                }
            }
            .confirmationDialog("Сортировка", isPresented: $isSortDialogPresented) {
                Button("По цене") {
                    viewModel.currentSort = .byPrice
                }
                Button("По рейтингу") {
                    viewModel.currentSort = .byRating
                }
                Button("По названию") {
                    viewModel.currentSort = .byName
                }
                Button("Закрыть", role: .cancel) {}
            }
            .task {
                await viewModel.loadNfts()
            }
        }
    }
}
