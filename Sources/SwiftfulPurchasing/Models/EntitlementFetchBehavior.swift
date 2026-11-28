//
//  EntitlementFetchBehavior.swift
//  SwiftfulPurchasing
//

import Foundation

/// How `PurchaseManager.getEntitlements(behavior:)` sources the user's entitlements.
public enum EntitlementFetchBehavior: String, Sendable, CaseIterable {
    /// Return the in-memory `entitlements` immediately. No service call.
    case cached
    /// Ask the service, which may answer from its own cache when it is fresh
    /// (RevenueCat: `.cachedOrFetched`). StoreKit always reads the device's current entitlements.
    case cachedOrFetch
    /// Force the service to fetch from its backend, bypassing any cache
    /// (RevenueCat: `.fetchCurrent`). Never prompts App Store sign-in.
    case alwaysFetch

    public var eventParameters: [String: Any] {
        ["entitlement_fetch_behavior": rawValue]
    }
}
