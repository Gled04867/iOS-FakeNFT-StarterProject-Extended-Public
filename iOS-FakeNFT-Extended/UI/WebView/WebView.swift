//
//  WebView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 26.11.2026.
//

import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    @Binding var isLoading: Bool
    @Binding var loadingError: String?
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let request = URLRequest(url: url)
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.load(request)
        return webView
    }

    func updateUIView(_ uiView: UIViewType, context: Context) {

    }

    func makeCoordinator() -> Coordinator {
        let binding = $isLoading
        let errorBinding = $loadingError

        return Coordinator(
            onLoadingChanged: { isLoading in
                binding.wrappedValue = isLoading
            },
            onError: { error in
                errorBinding.wrappedValue = error
            }
        )
    }
}

final class Coordinator: NSObject, WKNavigationDelegate {
    var onLoadingChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?

    init(
        onLoadingChanged: ((Bool) -> Void)? = nil,
        onError: ((String) -> Void)? = nil
    ) {
        self.onLoadingChanged = onLoadingChanged
        self.onError = onError
        super.init()
    }

    func webView(
        _ webView: WKWebView,
        didStartProvisionalNavigation navigation: WKNavigation?
    ) {
        onLoadingChanged?(true)
        onError?("")
    }

    func webView(
        _ webView: WKWebView,
        didFinish navigation: WKNavigation?
    ) {
        onLoadingChanged?(false)
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation?,
        withError error: Error
    ) {
        handleError(error)
    }

    func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation?,
        withError error: Error
    ) {
        handleError(error)
    }

    private func handleError(_ error: Error) {
        onLoadingChanged?(false)
        onError?(error.localizedDescription)
    }
}
