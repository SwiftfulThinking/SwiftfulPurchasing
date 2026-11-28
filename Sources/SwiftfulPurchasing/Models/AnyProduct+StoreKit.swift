//
//  AnyProduct+StoreKit.swift
//  SwiftfulPurchasing
//
//  Created by Nick Sarno on 9/27/24.
//
import StoreKit

public extension AnyProduct {

    init(storeKitProduct product: StoreKit.Product) {
        self.init(
            id: product.id,
            title: product.displayName,
            subtitle: product.description,
            priceString: product.displayPrice,
            productDuration: ProductDurationOption(unit: product.subscription?.subscriptionPeriod.unit),
            price: product.price,
            currencyCode: product.priceFormatStyle.currencyCode,
            freeTrialPeriod: ProductPeriod(freeTrialOffer: product.subscription?.introductoryOffer)
        )
    }

}

extension ProductPeriod {

    init?(freeTrialOffer offer: Product.SubscriptionOffer?) {
        guard let offer, offer.paymentMode == .freeTrial,
              let unit = ProductDurationOption(unit: offer.period.unit) else { return nil }
        self.init(value: offer.period.value, unit: unit)
    }
}

extension ProductDurationOption {

    init?(unit: Product.SubscriptionPeriod.Unit?) {
        if let unit {
            switch unit {
            case .day:
                self = .day
            case .week:
                self = .week
            case .month:
                self = .month
            case .year:
                self = .year
            default:
                return nil
            }
        } else {
            return nil
        }
    }
}
