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
    @Environment(\.self) var environment
    
    var body: some View {
        ZStack {
            switch parameter.value {
            case .continuous(let value, let range, let `default`):
                // Unfortunately we have to reconstitute the bindings here inline...
                let binding: Binding<CGFloat> = .init(
                    get: { value },
                    set: { parameter.value = .continuous(value: $0, range: range, default: `default`) }
                )
                HStack(spacing: 0) {
                    let w: CGFloat = 42
                    HStack {
                        Text(parameter.name)
                        Spacer()
                    }
                    .frame(width: 1.5 * w)

                    Slider(value: binding, in: range)
                    
//                    HStack {
//                        Spacer()
//                        let x = parameter.value.get() as? CGFloat ?? 0.0
//                        Text(String(format: "%.0f", x))
//                    }
//                    .frame(width: w)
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
                    get: { Color(cgColor: value) },
                    set: { color in
                        let resolved = color.resolve(in: environment)
                        parameter.value = .color(value: resolved.cgColor, default: `default`)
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
            case .any(_, _):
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

struct ParameterView: View {
    
    @ObservedObject var parameter: AnyParameter
    @Environment(\.self) var environment
    
    var body: some View {
        ZStack {
            switch parameter.payload {
            case var payload as FloatValue:
                let binding: Binding<CGFloat> = .init(
                    get: { payload.value },
                    set: { payload.setValue($0) }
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
            case var payload as StringValue:
                let binding: Binding<String> = .init(
                    get: { payload.value },
                    set: { payload.setValue($0) }
                )
                HStack {
                    Text(parameter.name)
                    TextField(parameter.name, text: binding)
                }
            case var payload as ColorValue:
                let binding: Binding<Color> = .init(
                    get: { Color(cgColor: payload.value) },
                    set: { color in
                        let resolved = color.resolve(in: environment)
                        payload.setValue(resolved.cgColor)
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
    VStack {
        ParameterView(parameter: AnyParameter(name: "Alpha", FloatValue(value: 0, range: 0...1, defaultValue: 0.5)))
        ParameterView(parameter: AnyParameter(name: "Text", StringValue(value: "Hello", defaultValue: "Hello")))
    }
}
