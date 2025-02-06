//
//  Parameter.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import Combine
import SwiftUI

enum Value {
    case continuous(value: CGFloat, range: ClosedRange<CGFloat>, `default`: CGFloat)
    case string(value: String, `default`: String)
    case color(value: CGColor, `default`: CGColor)
    case any(value: Any, `default`: Any) // yolo
    
    func get() -> Any {
        switch self {
        case .continuous(let value, _, _):
            return value
        case .string(let value, _):
            return value
        case .color(let value, _):
            return value
        case .any(let value, _):
            return value
        }
    }
}

class Parameter: ObservableObject, Identifiable {
    //
    let name: String
    @Published var value: Value
    var cancellables: [AnyCancellable] = []
    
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
    
    init(name: String, value: Any, default: Any) {
        self.name = name
        self.value = .any(value: value, default: `default`)
        
        
        let x: Any = ""
        
        switch x {
        case let _x as String:
            print(_x)
        default:
            print("")
        }
        
        
        if let bezierGrid = value as? [[BezierVertex]] {
            // set up cancellables
            for row in bezierGrid {
                for vertex in row {
                    let cancellable = vertex.objectWillChange.sink(receiveValue: { [weak self] _ in self?.objectWillChange.send() })
                    cancellables.append(cancellable)
                }
            }
        }
    }
    
    func restoreDefault() {
        switch value {
        case .continuous(_, let range, let `default`):
            self.value = .continuous(value: `default`, range: range, default: `default`)
        case .string(_, let `default`):
            self.value = .string(value: `default`, default: `default`)
        case .color(_, let `default`):
            self.value = .color(value: `default`, default: `default`)
        case .any(_, let `default`):
            self.value = .any(value: `default`, default: `default`)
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
