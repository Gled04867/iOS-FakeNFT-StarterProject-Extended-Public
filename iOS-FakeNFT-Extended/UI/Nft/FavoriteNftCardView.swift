//
//  FavoriteNftCardView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 30.11.2026.
//
import SwiftUI

struct FavoriteNftCardView: View {
    let nft: Nft
    let isLiked: Bool
    var onUnlike: (() -> Void)? = nil
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: nft.imagesURL.first) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Button {
                    onUnlike?()
                } label: {
                    Image(systemName: "heart.fill")
                        .foregroundColor(isLiked ? .redUniversal : .gray)
                        .font(.system(size: 21))
                        .padding(3)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(nft.name)
                    .font(.system(size: 14, weight: .bold))
                    .lineLimit(1)
                    .padding(.top, 4)
                
                HStack(spacing: 1) {
                    ForEach(1...5, id: \.self) { starIndex in
                        Image(systemName: "star.fill")
                            .font(.system(size: 8))
                            .foregroundColor(starIndex <= nft.rating ? .yellowUniversal : .gray.opacity(0.3))
                    }
                }
                
                Text("\(String(format: "%.2f", nft.price)) ETH")
                    .font(.system(size: 15, weight: .regular))
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 168)
    }
}
