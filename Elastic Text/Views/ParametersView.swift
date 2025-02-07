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
    
    @ObservedObject var parameter: AnyParameter
    @Environment(\.self) var environment
    
    init(_ parameter: AnyParameter) {
        self.parameter = parameter
    }
    
    var body: some View {
        ZStack {
            switch parameter.payload {
            case let payload as FloatValue:
                let binding: Binding<CGFloat> = .init(
                    get: { parameter.asFloat() ?? 0 },
                    set: { parameter.setValue($0) }
                )
                HStack(spacing: 0) {
                    let w: CGFloat = 42
                    HStack {
                        Text(parameter.name)
                        Spacer()
                    }
                    .frame(width: 1.5 * w)

                    Slider(value: binding, in: payload.range)
                }
            case _ as StringValue:
                let binding: Binding<String> = .init(
                    get: { parameter.asString() ?? "" },
                    set: { parameter.setValue($0) }
                )
                HStack {
                    Text(parameter.name)
                    TextField(parameter.name, text: binding)
                }
            case _ as ColorValue:
                let binding: Binding<Color> = .init(
                    get: { Color(cgColor: parameter.asColor() ?? .red) },
                    set: { color in
                        let resolved = color.resolve(in: environment)
                        parameter.setValue(resolved.cgColor)
                    }
                )
                HStack {
                    ColorPicker(selection: binding) {
                        HStack {
                            Text(parameter.name)
                            Spacer()
                        }
                    }
                }
            case let payload as IndexedValue:
                let binding: Binding<Int> = .init(
                    get: { parameter.asIndex() ?? 0 },
                    set: { parameter.setValue($0) }
                )
                Picker(parameter.name, selection: binding) {
                    ForEach(Array(payload.valueStrings.indices), id: \.self) { index in
                        Text(payload.valueStrings[index])
                            .tag(index)
                    }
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
