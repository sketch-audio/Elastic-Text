//
//  ContentView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var currentEditor: EditorType = .hello
    @State private var showTrailingInspector: Bool = false
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            VStack {
                ForEach(EditorType.allCases) { type in
                    Button {
                        currentEditor = type
                    } label: {
                        Text(type.name)
                    }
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
        //
        let editor = switch currentEditor {
        case .hello: AnyEditor(Hello())
        case .goodbye: AnyEditor(Goodbye())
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
