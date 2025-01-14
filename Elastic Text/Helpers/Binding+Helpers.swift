//
//  Binding+Helpers.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/14/25.
//

import SwiftUI

// MARK: - Binding + Convert
public extension Binding {
    static func convert<I: BinaryInteger, F: BinaryFloatingPoint>(_ intBinding: Binding<I>) -> Binding<F> {
        Binding<F> (
            get: { F(intBinding.wrappedValue) },
            set: { intBinding.wrappedValue = I($0) }
        )
    }

    static func convert<F: BinaryFloatingPoint, I: BinaryInteger>(_ floatBinding: Binding<F>) -> Binding<I> {
        Binding<I> (
            get: { I(floatBinding.wrappedValue) },
            set: { floatBinding.wrappedValue = F($0) }
        )
    }
}
