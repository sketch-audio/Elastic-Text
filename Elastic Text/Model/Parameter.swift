//
//  Parameter.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import SwiftUI

enum Value {
    case continuous(value: CGFloat, range: ClosedRange<CGFloat>, `default`: CGFloat)
    case string(value: String, `default`: String)
    case color(value: CGColor, `default`: CGColor)
    
    func get() -> Any {
        switch self {
        case .continuous(let value, _, _):
            return value
        case .string(let value, _):
            return value
        case .color(let value, _):
            return value
        }
    }
}

class Parameter: ObservableObject, Identifiable {
    //
    let name: String
    @Published var value: Value
    
    var key: String {
        name.camelCase()
    }
    
    init(name: String, value: CGFloat, range: ClosedRange<CGFloat>, default: CGFloat) {
        self.name = name
        self.value = .continuous(value: value, range: range, default: `default`)
    }
    
    init(name: String, value: String, default: String) {
        self.name = name
        self.value = .string(value: value, default: `default`)
    }
    
    init(name: String, value: CGColor, default: CGColor) {
        self.name = name
        self.value = .color(value: value, default: `default`)
    }
    
    func restoreDefault() {
        switch value {
        case .continuous(_, let range, let `default`):
            self.value = .continuous(value: `default`, range: range, default: `default`)
        case .string(_, let `default`):
            self.value = .string(value: `default`, default: `default`)
        case .color(_, let `default`):
            self.value = .color(value: `default`, default: `default`)
        }
    }
}

@dynamicMemberLookup
class ParameterGroup: Identifiable {
    //
    let name: String
    let parameters: [Parameter]
    
    var key: String {
        name.camelCase()
    }
    
    init(name: String, parameters: [Parameter]) {
        self.name = name
        self.parameters = parameters
    }
    
    // Dynamic member lookup
    subscript(dynamicMember member: String) -> Parameter? {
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
