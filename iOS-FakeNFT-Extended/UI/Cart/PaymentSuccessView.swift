import SwiftUI
import UIKit

struct PaymentSuccessView: View {
    let onReturnToCart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    illustration
                        .frame(maxWidth: 200)
                        .accessibilityHidden(true)

                    Text("Payment.success.message")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.ypBlack)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                }
                .frame(maxWidth: .infinity)
                .containerRelativeFrame(.vertical)
                .padding(.horizontal, 24)
            }
            .defaultScrollAnchor(.center)

            Button(action: onReturnToCart) {
                Text("Payment.success.returnToCart")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.whiteUniversal)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(
                        Color.blackUniversal,
                        in: RoundedRectangle(cornerRadius: 16)
                    )
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Color.ypWhite.ignoresSafeArea())
    }

    @ViewBuilder
    private var illustration: some View {
        if let image = UIImage(named: "paymentSuccess") {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 264)
        } else {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(Color.greenUniversal)
        }
    }
}
