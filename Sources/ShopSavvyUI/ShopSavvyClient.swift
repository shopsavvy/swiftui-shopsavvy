import Foundation
import ShopSavvySDK

/// Actor that wraps the ShopSavvy Swift SDK for thread-safe access from SwiftUI.
///
/// Initialize once and pass to view models or use from SwiftUI views.
///
/// ```swift
/// let client = ShopSavvyUIClient(apiKey: "ss_live_your_api_key_here")
///
/// let products = try await client.searchProducts(query: "airpods pro")
/// let offers = try await client.getCurrentOffers(identifier: "012345678901")
/// ```
public actor ShopSavvyUIClient {
    private let sdk: ShopSavvyClient

    /// Create a new ShopSavvy UI client.
    /// - Parameter apiKey: Your ShopSavvy API key (get one at https://shopsavvy.com/data)
    public init(apiKey: String) {
        self.sdk = ShopSavvyClient(apiKey: apiKey)
    }

    /// Create a new ShopSavvy UI client with custom configuration.
    /// - Parameters:
    ///   - apiKey: Your ShopSavvy API key
    ///   - baseURL: Custom API base URL
    ///   - timeoutInterval: Request timeout in seconds
    public init(apiKey: String, baseURL: String, timeoutInterval: TimeInterval = 30) {
        self.sdk = ShopSavvyClient(apiKey: apiKey, baseURL: baseURL, timeoutInterval: timeoutInterval)
    }

    // MARK: - Search

    /// Search for products by keyword.
    public func searchProducts(query: String, limit: Int? = nil, offset: Int? = nil) async throws -> ProductSearchResult {
        try await sdk.searchProducts(query: query, limit: limit, offset: offset)
    }

    // MARK: - Product Details

    /// Look up product details by identifier.
    public func getProductDetails(identifier: String) async throws -> ApiResponse<[ProductDetails]> {
        try await sdk.getProductDetails(identifier: identifier)
    }

    // MARK: - Offers

    /// Get current offers across retailers for a product.
    public func getCurrentOffers(identifier: String, retailer: String? = nil) async throws -> ApiResponse<[ProductWithOffers]> {
        try await sdk.getCurrentOffers(identifier: identifier, retailer: retailer)
    }

    // MARK: - Price History

    /// Get price history for a product.
    public func getPriceHistory(identifier: String, startDate: String, endDate: String, retailer: String? = nil) async throws -> ApiResponse<[OfferWithHistory]> {
        try await sdk.getPriceHistory(identifier: identifier, startDate: startDate, endDate: endDate, retailer: retailer)
    }

    /// Get price history for a product over the last N days.
    public func getPriceHistory(identifier: String, days: Int = 30, retailer: String? = nil) async throws -> ApiResponse<[OfferWithHistory]> {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let endDate = formatter.string(from: Date())
        let startDate = formatter.string(from: Calendar.current.date(byAdding: .day, value: -days, to: Date())!)
        return try await sdk.getPriceHistory(identifier: identifier, startDate: startDate, endDate: endDate, retailer: retailer)
    }
}
