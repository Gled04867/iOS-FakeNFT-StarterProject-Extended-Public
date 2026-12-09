import SwiftUI
import WebKit

struct PaymentTermsWebView: View {
    private enum LoadState {
        case loading
        case loaded
        case failed
    }

    @State private var loadState: LoadState = .loading
    @State private var reloadID = UUID()

    var body: some View {
        ZStack {
            TermsPage(loadState: $loadState)
                .id(reloadID)
                .opacity(loadState == .loaded ? 1 : 0)
                .accessibilityHidden(loadState != .loaded)

            switch loadState {
            case .loading:
                ProgressView()

            case .loaded:
                EmptyView()

            case .failed:
                VStack(spacing: 16) {
                    Text("Error.network")
                        .multilineTextAlignment(.center)

                    Button("Error.repeat") {
                        loadState = .loading
                        reloadID = UUID()
                    }
                }
                .padding(24)
            }
        }
        .background(Color.ypWhite)
    }

    private struct TermsPage: UIViewRepresentable {
        @Binding var loadState: LoadState

        func makeCoordinator() -> Coordinator {
            Coordinator(loadState: $loadState)
        }

        func makeUIView(context: Context) -> WKWebView {
            let webView = WKWebView()
            webView.navigationDelegate = context.coordinator

            if let url = URL(string: "https://yandex.ru/legal/practicum_termsofuse/") {
                webView.load(URLRequest(url: url))
            }

            return webView
        }

        func updateUIView(_ webView: WKWebView, context: Context) {}

        final class Coordinator: NSObject, WKNavigationDelegate {
            private let loadState: Binding<LoadState>

            init(loadState: Binding<LoadState>) {
                self.loadState = loadState
            }

            func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
                loadState.wrappedValue = .loaded
            }

            func webView(
                _ webView: WKWebView,
                didFailProvisionalNavigation navigation: WKNavigation!,
                withError error: Error
            ) {
                showError(error)
            }

            func webView(
                _ webView: WKWebView,
                didFail navigation: WKNavigation!,
                withError error: Error
            ) {
                showError(error)
            }

            private func showError(_ error: Error) {
                guard (error as? URLError)?.code != .cancelled else { return }
                loadState.wrappedValue = .failed
            }
        }
    }
}
