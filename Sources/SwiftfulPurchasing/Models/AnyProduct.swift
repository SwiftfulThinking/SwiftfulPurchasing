//
//  AnyProduct.swift
//  SwiftfulPurchasing
//
//  Created by Nick Sarno on 9/27/24.
//
import SwiftUI

public struct AnyProduct: Identifiable, Codable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let priceString: String
    public let productDuration: ProductDurationOption?
    /// Numeric price in `currencyCode`. Nil when the source didn't provide one.
    public let price: Decimal?
    /// ISO 4217 code of the store's currency (e.g. "USD").
    public let currencyCode: String?
    /// The product's free-trial introductory offer, if it has one. Whether *this user* can still
    /// redeem it is a separate question — ask `PurchaseManager.checkTrialEligibility(productId:)`.
    public let freeTrialPeriod: ProductPeriod?

    public init(
        id: String,
        title: String,
        subtitle: String,
        priceString: String,
        productDuration: ProductDurationOption?,
        price: Decimal? = nil,
        currencyCode: String? = nil,
        freeTrialPeriod: ProductPeriod? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.priceString = priceString
        self.productDuration = productDuration
        self.price = price
        self.currencyCode = currencyCode
        self.freeTrialPeriod = freeTrialPeriod
    }

    /// The price spread over one month (yearly / 12, weekly * 52 / 12, …). Nil without a price or duration.
    public var pricePerMonth: Decimal? {
        guard let price, let productDuration else { return nil }
        switch productDuration {
        case .year:  return price / 12
        case .month: return price
        case .week:  return price * 52 / 12
        case .day:   return price * 365 / 12
        }
    }

    /// Formats an amount in this product's currency (e.g. `pricePerMonth` → "$5.00").
    public func formattedPrice(_ amount: Decimal, locale: Locale = .current) -> String? {
        guard let currencyCode else { return nil }
        return amount.formatted(.currency(code: currencyCode).locale(locale))
    }

    public var priceStringWithDuration: String {
        if let productDuration {
            return "\(priceString) / \(productDuration.rawValue)"
        } else {
            return "\(priceString)"
        }
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case title
        case subtitle
        case priceString = "price_string"
        case productDuration = "product_duration"
        case price
        case currencyCode = "currency_code"
        case freeTrialPeriod = "free_trial_period"
    }

    public var eventParameters: [String: Any] {
        let dict: [String: Any?] = [
            "product_\(CodingKeys.id.rawValue)": id,
            "product_\(CodingKeys.title.rawValue)": title,
            "product_\(CodingKeys.subtitle.rawValue)": subtitle,
            "product_\(CodingKeys.priceString.rawValue)": priceString,
            "product_\(CodingKeys.productDuration.rawValue)": productDuration?.rawValue,
            "product_\(CodingKeys.price.rawValue)": price.map { NSDecimalNumber(decimal: $0).doubleValue },
            "product_\(CodingKeys.currencyCode.rawValue)": currencyCode,
            "product_\(CodingKeys.freeTrialPeriod.rawValue)": freeTrialPeriod?.description
        ]
        return dict.compactMapValues({ $0 })
    }

    public static let mockYearly: AnyProduct = AnyProduct(
        id: "mock.yearly.id",
        title: "Yearly subscription",
        subtitle: "This is a yearly subscription description.",
        priceString: "$99/year",
        productDuration: .year,
        price: 99,
        currencyCode: "USD",
        freeTrialPeriod: ProductPeriod(value: 7, unit: .day)
    )
    public static let mockMonthly: AnyProduct = AnyProduct(
        id: "mock.monthly.id",
        title: "Monthly subscription",
        subtitle: "This is a monthly subscription description.",
        priceString: "$10/month",
        productDuration: .month,
        price: 10,
        currencyCode: "USD"
    )

    public static var mocks: [AnyProduct] {
        [mockYearly, mockMonthly]
    }
}

extension Array where Element == AnyProduct {
    
    public var eventParameters: [String: Any] {
        var dict: [String: Any?] = [
            "products_count" : self.count,
            "products_ids" : self.compactMap({ $0.id }).sorted().joined(separator: ", "),
            "products_titles" : self.compactMap({ $0.title }).sorted().joined(separator: ", "),
        ]
        for product in self {
            for (key, value) in product.eventParameters {
                let uniqueKey = "\(key)_\(product.id)"
                dict[uniqueKey] = value
            }
        }
        return dict.compactMapValues({ $0 })
    }
}

public enum ProductDurationOption: String, Codable, Sendable {
    case year, month, week, day
}

/// A length of time such as a free trial: `value` × `unit` (7 days, 1 week, 1 month).
public struct ProductPeriod: Codable, Sendable, Hashable, CustomStringConvertible {
    public let value: Int
    public let unit: ProductDurationOption

    public init(value: Int, unit: ProductDurationOption) {
        self.value = value
        self.unit = unit
    }

    /// Whole days when the unit has a fixed length (day, week). Nil for month / year.
    public var days: Int? {
        switch unit {
        case .day: return value
        case .week: return value * 7
        case .month, .year: return nil
        }
    }

    /// "7 day", "1 week" — singular unit, for "7-day free trial" style copy.
    public var description: String {
        "\(value) \(unit.rawValue)"
    }
}
