//
//  FavoriteNftCell.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 30.11.2026.
//
import SwiftUI

struct FavoriteNftCardView: View {
    let nft: Nft
    var onUnlike: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: nft.images.first) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 168, height: 168)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Button {
                    onUnlike?()
                } label: {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                        .font(.system(size: 14))
                        .padding(6)
                }
            }
            
            Text(nft.name)
                .font(.system(size: 14, weight: .bold))
                .lineLimit(1)
                .padding(.top, 4)
            
            HStack(spacing: 1) {
                ForEach(1...5, id: \.self) { starIndex in
                    Image(systemName: "star.fill")
                        .font(.system(size: 8))
                        .foregroundColor(starIndex <= nft.rating ? .yellow : .gray.opacity(0.3))
                }
            }
            
            Text("\(String(format: "%.2f", nft.price)) ETH")
                .font(.system(size: 12, weight: .bold))
                .padding(.top, 2)
        }
        .frame(width: 168)
    }
}
