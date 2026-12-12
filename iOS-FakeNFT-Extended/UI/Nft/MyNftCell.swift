//
//  NftCell.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 29.11.2026.
//
import SwiftUI

struct MyNftCell: View {
    let nft: Nft
    let isLiked: Bool
    let onLikeTap: () -> Void
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            
            // 1. Картинка с сердечком поверх
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: nft.imagesURL.first) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 108, height: 108)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Сердечко
                Button(action: onLikeTap) {
                    Image(systemName: isLiked ? "heart.fill" : "heart")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(isLiked ? .red : .white)
                        .padding(6)
                }
            }
            
            
            
            
            
            // 2. Текстовая часть
            VStack(alignment: .leading, spacing: 6) {
                Text(nft.name)
                    .font(.system(size: 17, weight: .bold))
                    .lineLimit(1)
                
                // Рейтинг (звездочки)
                HStack(spacing: 2) {
                    ForEach(0..<5) { index in
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(index < nft.rating ? .yellowUniversal : .gray.opacity(0.3))
                    }
                }
                
                Text("от \(nft.author)")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .padding(.top, 4)
            }
            
            Spacer()
            
            // 3. Блок с ценой (как на макете)
            VStack(alignment: .leading, spacing: 2) {
                Text("Цена")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                
                Text("\(nft.price, specifier: "%.2f") ETH")
                    .font(.system(size: 15, weight: .bold))
            }
        }
        .padding(.vertical, 8)
    }
}
