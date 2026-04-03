import SwiftUI
import ShopSavvySDK

/// A SwiftUI view that displays a list of retailer offers for price comparison.
///
/// Offers are sorted by price (lowest first). The cheapest offer is highlighted.
///
/// ```swift
/// PriceComparisonView(
///     offers: productWithOffers.offers,
///     onOfferTap: { offer in
///         if let url = offer.url.flatMap({ URL(string: $0) }) {
///             openURL(url)
///         }
///     }
/// )
/// ```
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
public struct PriceComparisonView: View {
    let offers: [Offer]
    var currency: String = "USD"
    var onOfferTap: ((Offer) -> Void)?

    public init(
        offers: [Offer],
        currency: String = "USD",
        onOfferTap: ((Offer) -> Void)? = nil
    ) {
        self.offers = offers
        self.currency = currency
        self.onOfferTap = onOfferTap
    }

    private var sortedOffers: [Offer] {
        offers.sorted { ($0.price ?? .infinity) < ($1.price ?? .infinity) }
    }

    public var body: some View {
        if offers.isEmpty {
            ContentUnavailableView(
                "No Offers Available",
                systemImage: "tag.slash",
                description: Text("No retailer offers were found for this product.")
            )
        } else {
            List {
                ForEach(Array(sortedOffers.enumerated()), id: \.element.id) { index, offer in
                    Button {
                        onOfferTap?(offer)
                    } label: {
                        OfferRow(offer: offer, isLowest: index == 0, currency: currency)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
private struct OfferRow: View {
    let offer: Offer
    let isLowest: Bool
    let currency: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(offer.retailer ?? "Unknown Retailer")
                    .font(.body.weight(.medium))

                if let availability = offer.availability {
                    HStack(spacing: 4) {
                        Image(systemName: availability.localizedCaseInsensitiveContains("in stock") ? "checkmark.circle.fill" : "info.circle")
                            .font(.caption2)
                            .foregroundStyle(availability.localizedCaseInsensitiveContains("in stock") ? .green : .secondary)

                        Text(availability)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if let condition = offer.condition, condition != "New" {
                    Text(condition)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            Spacer()

            if let price = offer.price {
                Text(ProductCardView.formatPrice(price, currency: offer.currency ?? currency))
                    .font(.headline)
                    .foregroundStyle(isLowest ? Color.accentColor : Color.primary)
            } else {
                Text("N/A")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
