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
                            .padding([.leading, .trailing])
                            .padding([.top, .bottom], 4)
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
        switch parameter.value {
        case .continuous(let value, let range, let `default`):
            // Unfortunately we have to reconstitute the bindings here inline...
            let binding: Binding<CGFloat> = .init(
                get: { value },
                set: { parameter.value = .continuous(value: $0, range: range, default: `default`) }
            )
            HStack {
                Text(parameter.name)
                Slider(value: binding, in: range)
                Text(String(format: "%.0f", value))
            }
        case .string(let value, let `default`):
            let binding: Binding<String> = .init(
                get: { value },
                set: {  parameter.value = .string(value: $0, default: `default`) }
            )
            HStack {
                Text(parameter.name)
                TextField(parameter.name, text: binding)
            }
        case .color(let value, let `default`):
            let binding: Binding<Color> = .init(
                get: { Color(nsColor: value) },
                set: { parameter.value = .color(value: NSColor($0), default: `default`) }
            )
            HStack {
                ColorPicker(selection: binding) {
                    HStack {
                        Text(parameter.name)
                        Spacer()
                    }
                }
            }
        }
    }
}

