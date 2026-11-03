//
//  EntitlementOwnershipOption.swift
//  SwiftfulPurchasing
//
//  Created by Nick Sarno on 9/27/24.
//

public enum EntitlementOwnershipOption: Codable, Sendable {
    /// The user bought it themselves.
    case purchased
    /// Shared to the user by a family member (Family Sharing).
    case familyShared
    /// Access granted to the user through an organization (B2B seat).
    /// RevenueCat only; StoreKit has no equivalent.
    case assigned
    /// The ownership type could not be determined.
    case unknown
}
