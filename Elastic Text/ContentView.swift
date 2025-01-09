//
//  ContentView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var showTrailingInspector: Bool = false
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
        } detail: {
            CanvasView()
                .inspector(isPresented: $showTrailingInspector) {
                    //
                }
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
}

#Preview {
    ContentView()
}
