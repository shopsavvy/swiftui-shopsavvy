import SwiftUI
import ShopSavvySDK

/// A SwiftUI card view displaying product information.
///
/// Shows product image, title, brand, and optional price.
///
/// ```swift
/// ProductCardView(product: myProduct, bestPrice: 199.99)
/// ```
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
public struct ProductCardView: View {
    let product: ProductDetails
    var bestPrice: Double?
    var currency: String = "USD"
    var onTap: (() -> Void)?

    public init(
        product: ProductDetails,
        bestPrice: Double? = nil,
        currency: String = "USD",
        onTap: (() -> Void)? = nil
    ) {
        self.product = product
        self.bestPrice = bestPrice
        self.currency = currency
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: { onTap?() }) {
            HStack(alignment: .top, spacing: 12) {
                // Product image
                AsyncImage(url: product.images?.first.flatMap { URL(string: $0) }) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .failure:
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 4) {
                    if let brand = product.brand {
                        Text(brand)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(product.title)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    if let price = bestPrice {
                        Text(Self.formatPrice(price, currency: currency))
                            .font(.headline)
                            .foregroundStyle(.tint)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(12)
        }
        .buttonStyle(.plain)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }

    static func formatPrice(_ price: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: price)) ?? String(format: "%.2f", price)
    }
}
