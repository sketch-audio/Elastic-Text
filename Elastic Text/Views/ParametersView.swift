//
//  ParametersView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import SwiftUI

struct ParametersView<E: Editor>: View {
    //
    let editor: E
    
    var body: some View {
        VStack {
            ForEach(editor.allParameters.groups) { group in
                VStack {
                    ForEach(group.parameters) { parameter in
                        ParameterControl(parameter: parameter)
                    }
                }
            }
        }
    }
}

// MARK: - ParameterControl

struct ParameterControl: View {
    //
    @ObservedObject var parameter: Parameter
    
    var body: some View {
        HStack {
            Text(parameter.name)
            Slider(value: $parameter.value, in: parameter.range)
            Text(String(format: "%.0f", parameter.value))
        }
    }
}

