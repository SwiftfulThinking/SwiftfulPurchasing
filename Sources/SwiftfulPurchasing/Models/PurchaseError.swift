//
//  PurchaseError.swift
//  SwiftfulPurchasing
//

import Foundation

/// Errors every `PurchaseService` reports the same way, so apps can branch on them.
public enum PurchaseError: LocalizedError, Sendable {
    /// The user dismissed the App Store purchase sheet. Not a failure: don't show an alert.
    case userCancelled

    public var errorDescription: String? {
        switch self {
        case .userCancelled: return "The purchase was cancelled."
        }
    }
}

public extension Error {
    /// True when the user cancelled the purchase sheet (`PurchaseError.userCancelled`).
    var isPurchaseCancelled: Bool {
        (self as? PurchaseError) == .userCancelled
    }
}
