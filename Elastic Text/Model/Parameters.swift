//
//  Parameters.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/5/25.
//

import Combine
import CoreGraphics
import Foundation

protocol ParameterValue {
    associatedtype Value
    var value: Value { get }
    var defaultValue: Value { get }
    mutating func setValue(_ value: Value)
    mutating func restoreDefault()
}

class AnyParameter: ObservableObject, Identifiable {
    let id = UUID()
    
    let name: String
    @Published private(set) var payload: Any
    private var restoreDefaultAction: (() -> Void)? = nil

    init<T: ParameterValue>(name: String, _ value: T) {
        self.name = name
        self.payload = value
        
        self.restoreDefaultAction = { [weak self] in
            guard let self else { return }
            
            if var typed = payload as? T {
                typed.restoreDefault()
                payload = typed // Force refresh.
            }
        }
    }
    
    func restoreDefault() {
        restoreDefaultAction?()
    }
}

extension AnyParameter {
    static func float(name: String, value: CGFloat, range: ClosedRange<CGFloat>, defaultValue: CGFloat) -> AnyParameter {
        return .init(name: name, FloatValue(value: value, range: range, defaultValue: defaultValue))
    }
    
    func asFloat() -> CGFloat? {
        return (payload as? FloatValue)?.value
    }
    
    static func string(name: String, value: String, defaultValue: String) -> AnyParameter {
        return .init(name: name, StringValue(value: value, defaultValue: defaultValue))
    }
    
    func asString() -> String? {
        return (payload as? StringValue)?.value
    }
    
    static func color(name: String, value: CGColor, defaultValue: CGColor) -> AnyParameter {
        return .init(name: name, ColorValue(value: value, defaultValue: defaultValue))
    }
    
    func asColor() -> CGColor? {
        return (payload as? ColorValue)?.value
    }
}

// MARK: - Values

struct FloatValue: ParameterValue {
    var value: CGFloat
    let range: ClosedRange<CGFloat>
    let defaultValue: CGFloat
    
    init(value: CGFloat, range: ClosedRange<CGFloat>, defaultValue: CGFloat) {
        self.value = value
        self.range = range
        self.defaultValue = defaultValue
    }
    
    mutating func setValue(_ value: CGFloat) {
        self.value = value
    }
    
    mutating func restoreDefault() {
        value = defaultValue
    }
}

struct StringValue: ParameterValue {
    var value: String
    let defaultValue: String
    
    init(value: String, defaultValue: String) {
        self.value = value
        self.defaultValue = defaultValue
    }
    
    mutating func setValue(_ value: String) {
        self.value = value
    }
    
    mutating func restoreDefault() {
        value = defaultValue
    }
}

struct ColorValue: ParameterValue {
    var value: CGColor
    let defaultValue: CGColor
    
    init(value: CGColor, defaultValue: CGColor) {
        self.value = value
        self.defaultValue = defaultValue
    }
    
    mutating func setValue(_ value: CGColor) {
        self.value = value
    }
    
    mutating func restoreDefault() {
        value = defaultValue
    }
}
