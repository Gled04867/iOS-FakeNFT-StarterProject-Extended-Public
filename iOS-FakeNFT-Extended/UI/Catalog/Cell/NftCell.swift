//
//  NftCell.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 27.11.2026.
//

import SwiftUI

struct NftCell: View {
    let nft: Nft

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: nft.imagesURL.first) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 108, height: 108)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))

                NftFavoriteButton(nftID: nft.id)
            }
            .padding(.bottom, 8)

            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { number in
                    Image(.star)
                        .resizable()
                        .frame(width: 12, height: 12)
                        .foregroundStyle(
                            number <= nft.rating ? .yellowUniversal : .ypLightGray
                        )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 4)

            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(nft.name.prefix(1).uppercased() + nft.name.dropFirst())
                        .font(.bodyBold)
                        .lineLimit(1)

                    Text(String(format: "%.2f ETH", nft.price))
                        .font(.caption3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                NftCartButton(nftID: nft.id)
            }
            .frame(height: 40)

            Spacer()
        }
        .frame(width: 108, height: 192)
    }
}

private struct NftFavoriteButton: View {
    @Environment(ServicesAssembly.self) private var service
    @State private var isPulsing = false

    let nftID: String

    private var isActive: Bool {
        service.nftActionStore.activeAction == .favorite(nftID)
    }

    private var normalColor: Color {
        service.nftActionStore.favoriteIDs.contains(nftID)
            ? .redUniversal
            : .whiteUniversal
    }

    var body: some View {
        Button {
            Task {
                await service.nftActionStore.toggleFavorite(for: nftID)
            }
        } label: {
            Image(.like)
                .resizable()
                .foregroundColor(isPulsing ? .grayUniversal : normalColor)
        }
        .frame(width: 42, height: 42)
        .disabled(service.nftActionStore.isUpdating)
        .onChange(of: isActive, initial: true) { _, active in
            if active {
                isPulsing = false
                withAnimation(
                    .easeInOut(duration: 0.8)
                        .repeatForever(autoreverses: true)
                ) {
                    isPulsing = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.2)) {
                    isPulsing = false
                }
            }
        }
    }
}

private struct NftCartButton: View {
    @Environment(ServicesAssembly.self) private var service
    @State private var isPulsing = false

    let nftID: String

    private var isActive: Bool {
        service.nftActionStore.activeAction == .cart(nftID)
    }

    var body: some View {
        Button {
            Task {
                await service.nftActionStore.toggleCart(for: nftID)
            }
        } label: {
            Image(
                service.nftActionStore.cartIDs.contains(nftID)
                    ? .cartRemove
                    : .cartAdd
            )
            .resizable()
            .foregroundColor(isPulsing ? .grayUniversal : .primary)
        }
        .frame(width: 40, height: 40)
        .disabled(service.nftActionStore.isUpdating)
        .onChange(of: isActive, initial: true) { _, active in
            if active {
                isPulsing = false
                withAnimation(
                    .easeInOut(duration: 0.8)
                        .repeatForever(autoreverses: true)
                ) {
                    isPulsing = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.2)) {
                    isPulsing = false
                }
            }
        }
    }
}

