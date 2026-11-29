//
//  NftCell.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 29.11.2026.
//
import SwiftUI

struct NftCell: View {
    let nft: Nft
    let isLiked: Bool
    let onLikeTap: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // 1. Картинка
            AsyncImage(url: nft.images.first) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                ProgressView()
            }
            .frame(width: 108, height: 108)
            .cornerRadius(12)
            
            // 2. Текстовая часть
            VStack(alignment: .leading, spacing: 4) {
                
                // Название и сердечко
                HStack {
                    Text(nft.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Button(action: onLikeTap) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .foregroundColor(isLiked ? .red : .gray)
                            .font(.system(size: 18))
                    }
                }
                
                // Рейтинг (звездочки)
                HStack(spacing: 2) {
                    ForEach(0..<5) { index in
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(index < nft.rating ? .yellow : .gray.opacity(0.3))
                    }
                }
                
                Spacer()
                
                // Автор и цена
                VStack(alignment: .leading, spacing: 2) {
                    Text("от \(nft.author)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Text("\(nft.price, specifier: "%.2f") ETH")
                        .font(.subheadline)
                        .fontWeight(.bold)
                }
            }
            .frame(height: 108) // Выравниваем по высоте картинки
        }
        .padding(.vertical, 8)
    }
}

