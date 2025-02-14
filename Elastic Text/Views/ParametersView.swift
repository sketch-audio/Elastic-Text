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
            ForEach(editor.params.groups) { group in
                VStack {
                    ForEach(group.parameters) { parameter in
                        ParameterView(parameter)
                            .padding([.leading, .trailing])
                            .padding([.top, .bottom], 4)
                    }
                }
            }
        }
    }
}

// MARK: - ParameterView

struct ParameterView: View {
    
    @State var parameter: AnyParameter
    @Environment(\.self) var environment
    
    init(_ parameter: AnyParameter) {
        self.parameter = parameter
    }
    
    var body: some View {
        ZStack {
            switch parameter.wrappedValue {
            case let wrapped as FloatValue:
                HStack(spacing: 0) {
                    HStack {
                        Text(parameter.name)
                        Spacer()
                    }
                    .frame(width: 64)

                    Slider(value: $parameter.toFloat, in: wrapped.range)
                }
            case _ as StringValue:
                HStack {
                    Text(parameter.name)
                    TextField(parameter.name, text: $parameter.toString)
                }
            case _ as ColorValue:
                HStack {
                    ColorPicker(selection: $parameter.toColor) {
                        HStack {
                            Text(parameter.name)
                            Spacer()
                        }
                    }
                }
            case let wrapped as IndexedValue:
                Picker(parameter.name, selection: $parameter.toIndex) {
                    ForEach(Array(wrapped.valueStrings.indices), id: \.self) { index in
                        Text(wrapped.valueStrings[index])
                            .tag(index)
                    }
                }
            case _ as BoolValue:
                HStack {
                    Text(parameter.name)
                    Spacer()
                    Toggle("", isOn: $parameter.toBool) // Label trailing on macOS.
                }
            default:
                EmptyView()
            }
        }
        .contentShape(.rect)
        .contextMenu {
            Button {
                parameter.restoreDefault()
            } label: {
                Text("Reset to Default")
            }
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ParameterView(.string(name: "Text", value: "Hello", defaultValue: "Hello"))
        ParameterView(.color(name: "Color", value: .red, defaultValue: .red))
        ParameterView(.float(name: "Amount", value: 0, range: 0...1, defaultValue: 0))
        ParameterView(.indexed(name: "Quality", value: 0, valueStrings: ["Low", "Med.", "High"], defaultValue: 0))
    }
    .padding()
}
