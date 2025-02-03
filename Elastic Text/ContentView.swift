//
//  ContentView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var currentEditor: EditorType = .hello
    @State private var showTrailingInspector: Bool = true
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            VStack {
                ForEach(EditorType.allCases) { type in
                    HStack {
                        Button {
                            currentEditor = type
                        } label: {
                            Text(type.name)
                        }
                        Spacer()
                    }
                    .padding([.leading, .trailing])
                }
            }
        } detail: {
            makeCanvas()
        }
        .toolbar {
            HStack {
                Button {
                    showTrailingInspector.toggle()
                } label: {
                    Label("Show Inspector", systemImage: "info.circle")
                }
            }
        }
    }
    
    @ViewBuilder
    private func makeCanvas() -> some View {
        // Not a fan of this AnyEditor thing, but oh well.
        let editor = switch currentEditor {
        case .hello: AnyEditor(Hello())
        case .centerText: AnyEditor(CenterText())
        case .cube: AnyEditor(Cube())
        case .circle: AnyEditor(Circle())
        case .xyz: AnyEditor(XYZ())
        case .squishy: AnyEditor(Squishy())
        case .replicate: AnyEditor(Replicate())
        case .funHouse: AnyEditor(FunHouse())
        case .quilt: AnyEditor(Quilt())
        }
        
        CanvasView(editor: editor)
            .inspector(isPresented: $showTrailingInspector) {
                ParametersView(editor: editor)
            }
    }
}

#Preview {
    ContentView()
}
