//
//  Parameter.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import SwiftUI

class Parameter: ObservableObject, Identifiable {
    //
    let name: String
    @Published var value: CGFloat
    let range: ClosedRange<CGFloat>
    let `default`: CGFloat
    
    var key: String {
        name.camelCase()
    }
    
    init(name: String, value: CGFloat, range: ClosedRange<CGFloat>, default: CGFloat) {
        self.name = name
        self.value = value
        self.range = range
        self.default = `default`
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
