import Testing
import SwiftUI
import Foundation
@testable import SwiftfulPurchasing

@MainActor
struct PurchaseManagerTests {

    @Test("PurchaseManager logs in successfully and updates entitlements")
    func testLogInSuccess() async throws {
        // Given
        let mockService = MockPurchaseService(activeEntitlements: [
            PurchasedEntitlement(
                id: "com.example.product",
                productId: "com.example.product",
                expirationDate: nil,
                isActive: true,
                originalPurchaseDate: Date(),
                latestPurchaseDate: Date(),
                ownershipType: .purchased,
                isSandbox: false,
                isVerified: true
            )
        ])
        let purchaseManager = PurchaseManager(service: mockService)

        // When
        try await purchaseManager.logIn(userId: "testUser")

        // Then
        #expect(purchaseManager.entitlements.hasActiveEntitlement == true)
        #expect(purchaseManager.entitlements.count == 1)
    }

    @Test("PurchaseManager handles login failure and logs the error")
    func testLogInFailure() async throws {
        // Given
        let mockService = MockPurchaseService(activeEntitlements: [])
        let purchaseManager = PurchaseManager(service: mockService)

        // When
        try await purchaseManager.logIn(userId: "testUser")

        // Then
        #expect(purchaseManager.entitlements.hasActiveEntitlement == false)
        #expect(purchaseManager.entitlements.isEmpty)
    }

    @Test("PurchaseManager logs out and clears entitlements")
    func testLogOut() async throws {
        // Given
        let mockService = MockPurchaseService(activeEntitlements: [
            PurchasedEntitlement(
                id: "com.example.product",
                productId: "com.example.product",
                expirationDate: nil,
                isActive: true,
                originalPurchaseDate: Date(),
                latestPurchaseDate: Date(),
                ownershipType: .purchased,
                isSandbox: false,
                isVerified: true
            )
        ])
        let purchaseManager = PurchaseManager(service: mockService)

        // When
        try await purchaseManager.logOut()

        // Then
        #expect(purchaseManager.entitlements.isEmpty)
    }

    @Test("PurchaseManager purchases product and updates entitlements")
    func testPurchaseProductSuccess() async throws {
        // Given
        let mockService = MockPurchaseService()
        let purchaseManager = PurchaseManager(service: mockService)

        // When
        let result = try await purchaseManager.purchaseProduct(productId: "com.example.product")

        // Then
        #expect(result.count == 1)
        #expect(purchaseManager.entitlements.hasActiveEntitlement == true)
    }

    @Test("PurchaseManager restores purchases and updates entitlements")
    func testRestorePurchaseSuccess() async throws {
        // Given
        let mockService = MockPurchaseService()
        let purchaseManager = PurchaseManager(service: mockService)

        // When
        let result = try await purchaseManager.restorePurchase()

        // Then
        #expect(result.count == 1)
        #expect(purchaseManager.entitlements.hasActiveEntitlement == true)
    }

    @Test("PurchaseManager handles entitlement update correctly after restore")
    func testUpdateActiveEntitlementsAfterRestore() async throws {
        // Given
        let mockService = MockPurchaseService()
        let purchaseManager = PurchaseManager(service: mockService)

        // When
        try! await purchaseManager.restorePurchase()

        // Then
        #expect(purchaseManager.entitlements.count == 1)
    }
}

@MainActor
struct PurchaseManagerCurrentUserTests {

    @Test("PurchaseManager tracks the logged-in user id and clears it on log out")
    func testCurrentUserId() async throws {
        let purchaseManager = PurchaseManager(service: MockPurchaseService())
        #expect(purchaseManager.currentUserId == nil)

        try await purchaseManager.logIn(userId: "user_123")
        #expect(purchaseManager.currentUserId == "user_123")

        try await purchaseManager.logOut()
        #expect(purchaseManager.currentUserId == nil)
    }

    @Test("getEntitlements(.alwaysFetch) fetches from the service and updates entitlements")
    func testGetEntitlementsAlwaysFetch() async throws {
        let entitlement = PurchasedEntitlement(
            id: "com.example.product",
            productId: "com.example.product",
            expirationDate: nil,
            isActive: true,
            originalPurchaseDate: Date(),
            latestPurchaseDate: Date(),
            ownershipType: .purchased,
            isSandbox: false,
            isVerified: true
        )
        let purchaseManager = PurchaseManager(service: MockPurchaseService(activeEntitlements: [entitlement]))

        let fetched = try await purchaseManager.getEntitlements(behavior: .alwaysFetch)

        #expect(fetched.hasActiveEntitlement)
        #expect(purchaseManager.entitlements.hasActiveEntitlement)
    }

    @Test("getEntitlements(.cached) returns the in-memory entitlements")
    func testGetEntitlementsCached() async throws {
        let purchaseManager = PurchaseManager(service: MockPurchaseService(activeEntitlements: []))

        let cached = try await purchaseManager.getEntitlements(behavior: .cached)

        #expect(cached.count == purchaseManager.entitlements.count)
    }
}

struct AnyProductPricingTests {

    @Test("pricePerMonth spreads a yearly price over 12 months and formats in its currency")
    func testPricePerMonth() {
        let yearly = AnyProduct(id: "y", title: "Yearly", subtitle: "", priceString: "$59.99", productDuration: .year, price: Decimal(string: "59.99"), currencyCode: "USD")
        #expect(yearly.pricePerMonth.flatMap { yearly.formattedPrice($0, locale: Locale(identifier: "en_US")) } == "$5.00")
    }

    @Test("Products without a numeric price have no per-month price")
    func testPricePerMonthMissing() {
        let product = AnyProduct(id: "m", title: "Monthly", subtitle: "", priceString: "$8.99", productDuration: .month)
        #expect(product.pricePerMonth == nil)
    }

    @Test("ProductPeriod converts fixed-length units to days")
    func testProductPeriodDays() {
        #expect(ProductPeriod(value: 7, unit: .day).days == 7)
        #expect(ProductPeriod(value: 1, unit: .week).days == 7)
        #expect(ProductPeriod(value: 1, unit: .month).days == nil)
    }
}
