//
//  Parameters.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/5/25.
//

import CoreGraphics
import Foundation
import SwiftUI

protocol ParameterValue: AnyObject {
    associatedtype Value
    var value: Value { get set }
    var defaultValue: Value { get }
    func restoreDefault()
}

@Observable
class AnyParameter: Identifiable {
    //
    let name: String
    private(set) var wrappedValue: Any
    
    private var setValueAction: ((Any) -> Void)? = nil
    private var restoreDefaultAction: (() -> Void)? = nil
    
    // Dynamic member lookup
    var key: String {
        name.camelCase()
    }

    init<T: ParameterValue>(name: String, _ value: T) {
        self.name = name
        self.wrappedValue = value
        
        self.setValueAction = { [weak self] in
            guard let self else { return }
            
            if let typed = wrappedValue as? T, let value = $0 as? T.Value {
                typed.value = value
            }
        }
        
        self.restoreDefaultAction = { [weak self] in
            guard let self else { return }
            
            if let typed = wrappedValue as? T {
                typed.restoreDefault()
            }
        }
    }
    
    func setValue(_ value: Any) {
        setValueAction?(value)
    }
    
    func restoreDefault() {
        restoreDefaultAction?()
    }
}

// MARK: - Helpers

extension AnyParameter {
    static func float(name: String, value: CGFloat, range: ClosedRange<CGFloat>, defaultValue: CGFloat) -> AnyParameter {
        return .init(name: name, FloatValue(value: value, range: range, defaultValue: defaultValue))
    }
    
    func asFloat() -> CGFloat? {
        return (wrappedValue as? FloatValue)?.value
    }
    
    var toFloat: CGFloat {
        get { asFloat() ?? 0 }
        set { setValue(newValue as Any) }
    }
    
    static func string(name: String, value: String, defaultValue: String) -> AnyParameter {
        return .init(name: name, StringValue(value: value, defaultValue: defaultValue))
    }
    
    func asString() -> String? {
        return (wrappedValue as? StringValue)?.value
    }
    
    var toString: String {
        get { asString() ?? "" }
        set { setValue(newValue as Any) }
    }
    
    static func color(name: String, value: CGColor, defaultValue: CGColor) -> AnyParameter {
        return .init(name: name, ColorValue(value: value, defaultValue: defaultValue))
    }
    
    func asColor() -> CGColor? {
        return (wrappedValue as? ColorValue)?.value
    }
    
    var toColor: Color {
        get { Color(cgColor: asColor() ?? .red) }
        set { setValue(newValue.cgColor as Any) }
    }
    
    static func indexed(name: String, value: Int, valueStrings: [String], defaultValue: Int) -> AnyParameter {
        return .init(name: name, IndexedValue(value: value, valueStrings: valueStrings, defaultValue: defaultValue))
    }
    
    func asIndex() -> Int? {
        return (wrappedValue as? IndexedValue)?.value
    }
    
    var toIndex: Int {
        get { asIndex() ?? 0 }
        set { setValue(newValue as Any) }
    }
    
    static func boolean(name: String, value: Bool, defaultValue: Bool) -> AnyParameter {
        return .init(name: name, BoolValue(value: value, defaultValue: defaultValue))
    }
    
    func asBool() -> Bool? {
        return (wrappedValue as? BoolValue)?.value
    }
    
    var toBool: Bool {
        get { asBool() ?? false }
        set { setValue(newValue as Any) }
    }
}

// MARK: - Values

@Observable
class FloatValue: ParameterValue {
    var value: CGFloat
    let range: ClosedRange<CGFloat>
    let defaultValue: CGFloat
    
    init(value: CGFloat, range: ClosedRange<CGFloat>, defaultValue: CGFloat) {
        self.value = value
        self.range = range
        self.defaultValue = defaultValue
    }
    
    func restoreDefault() {
        value = defaultValue
    }
}

@Observable
class StringValue: ParameterValue {
    var value: String
    let defaultValue: String
    
    init(value: String, defaultValue: String) {
        self.value = value
        self.defaultValue = defaultValue
    }
    
    func restoreDefault() {
        value = defaultValue
    }
}

@Observable
class ColorValue: ParameterValue {
    var value: CGColor
    let defaultValue: CGColor
    
    init(value: CGColor, defaultValue: CGColor) {
        self.value = value
        self.defaultValue = defaultValue
    }
    
    func restoreDefault() {
        value = defaultValue
    }
}

@Observable
class IndexedValue: ParameterValue {
    var value: Int
    let valueStrings: [String]
    let defaultValue: Int
    
    init(value: Int, valueStrings: [String], defaultValue: Int) {
        self.value = value
        self.valueStrings = valueStrings
        self.defaultValue = defaultValue
    }
    
    func restoreDefault() {
        value = defaultValue
    }
}

@Observable
class BoolValue: ParameterValue {
    var value: Bool
    let defaultValue: Bool
    
    init(value: Bool, defaultValue: Bool) {
        self.value = value
        self.defaultValue = defaultValue
    }
    
    func restoreDefault() {
        value = defaultValue
    }
}

// MARK: - Groups

@dynamicMemberLookup
class ParameterGroup: Identifiable {
    //
    let name: String
    let parameters: [AnyParameter]
    
    var key: String {
        name.camelCase()
    }
    
    init(name: String, parameters: [AnyParameter]) {
        self.name = name
        self.parameters = parameters
    }
    
    // Dynamic member lookup
    subscript(dynamicMember member: String) -> AnyParameter? {
        return parameters.first { $0.key == member }
    }
}

@dynamicMemberLookup
class AllParameters {
    //
    let groups: [ParameterGroup]
    
    init(groups: [ParameterGroup]) {
        self.groups = groups
    }
    
    // Dynamic member lookup
    subscript(dynamicMember member: String) -> ParameterGroup? {
        return groups.first { $0.key == member }
    }
}
