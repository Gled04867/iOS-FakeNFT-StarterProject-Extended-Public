//
//  AuthorWebsiteView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 26.11.2026.
//

import SwiftUI

struct AuthorWebsiteView: View {
    @State private var isLoading = true
    @State private var loadingError: String?
    let url: URL

    var body: some View {
        ZStack {
            WebView(
                isLoading: $isLoading,
                loadingError: $loadingError,
                url: url
            )

            if let loadingError, !loadingError.isEmpty {
                ContentUnavailableView(
                    "Не удалось загрузить страницу",
                    systemImage: SystemImage.wifiExclamationmark,
                    description: Text(loadingError)
                )
            }

            if isLoading {
                ProgressView()
            }
        }
    }
}
