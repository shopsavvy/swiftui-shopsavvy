import Foundation
import ShopSavvySDK

/// Observable view model for product search.
///
/// Drives SwiftUI views with product search results, loading state, and error handling.
///
/// ```swift
/// @State private var viewModel = ProductSearchViewModel(client: myClient)
///
/// var body: some View {
///     ProductSearchView(viewModel: viewModel)
///         .task { await viewModel.search(query: "airpods") }
/// }
/// ```
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@Observable
public final class ProductSearchViewModel {
    public private(set) var products: [ProductDetails] = []
    public private(set) var isLoading = false
    public private(set) var error: Error?

    private let client: ShopSavvyUIClient

    public init(client: ShopSavvyUIClient) {
        self.client = client
    }

    /// Search for products by keyword.
    @MainActor
    public func search(query: String, limit: Int? = nil) async {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            products = []
            return
        }

        isLoading = true
        error = nil

        do {
            let result = try await client.searchProducts(query: query, limit: limit)
            products = result.data
        } catch {
            self.error = error
        }

        isLoading = false
    }

    /// Clear current results and error.
    @MainActor
    public func clear() {
        products = []
        error = nil
    }
}

/// Observable view model for price comparison.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@Observable
public final class PriceComparisonViewModel {
    public private(set) var product: ProductWithOffers?
    public private(set) var isLoading = false
    public private(set) var error: Error?

    private let client: ShopSavvyUIClient

    public init(client: ShopSavvyUIClient) {
        self.client = client
    }

    /// Load offers for a product identifier.
    @MainActor
    public func loadOffers(identifier: String) async {
        isLoading = true
        error = nil

        do {
            let result = try await client.getCurrentOffers(identifier: identifier)
            product = result.data.first
        } catch {
            self.error = error
        }

        isLoading = false
    }

    /// The cheapest available offer, if any.
    public var bestOffer: Offer? {
        product?.offers
            .filter { $0.price != nil }
            .min(by: { ($0.price ?? .infinity) < ($1.price ?? .infinity) })
    }
}

/// Observable view model for price history.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@Observable
public final class PriceHistoryViewModel {
    public private(set) var history: [OfferWithHistory] = []
    public private(set) var isLoading = false
    public private(set) var error: Error?

    private let client: ShopSavvyUIClient

    public init(client: ShopSavvyUIClient) {
        self.client = client
    }

    /// Load price history for a product.
    @MainActor
    public func loadHistory(identifier: String, days: Int = 30) async {
        isLoading = true
        error = nil

        do {
            let result = try await client.getPriceHistory(identifier: identifier, days: days)
            history = result.data
        } catch {
            self.error = error
        }

        isLoading = false
    }
}
