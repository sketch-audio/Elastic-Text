//
//  ContentView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

struct ContentView: View {

    @State private var currentEditor: EditorType = .centerText
    @State private var showTrailingInspector: Bool = true
    @State private var showFontBrowser: Bool = false
    @State private var showFontLibrary: Bool = false
    @State private var fontLibraryVersion: Int = 0

    private let registry = FontRegistry.shared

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

                Divider()
                    .padding(.vertical, 8)

                HStack {
                    Button {
                        showFontBrowser = true
                    } label: {
                        Label("Browse Fonts", systemImage: "plus.circle")
                    }
                    Spacer()
                }
                .padding([.leading, .trailing])

                HStack {
                    Button {
                        showFontLibrary = true
                    } label: {
                        Label("Font Library", systemImage: "textformat")
                    }
                    Spacer()
                }
                .padding([.leading, .trailing])
            }
        } detail: {
            makeCanvas()
                .id(fontLibraryVersion)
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
        .sheet(isPresented: $showFontBrowser) {
            GoogleFontsBrowserView()
        }
        .sheet(isPresented: $showFontLibrary) {
            FontLibraryView()
        }
        .onChange(of: registry.libraryFonts.count) {
            fontLibraryVersion += 1
        }
    }
    
    @ViewBuilder
    private func makeCanvas() -> some View {
        // Not a fan of this AnyEditor thing, but oh well.
        let editor = switch currentEditor {
        case .centerText: AnyEditor(CenterText())
        case .cube: AnyEditor(Cube())
        case .circle: AnyEditor(Circle())
        case .xyz: AnyEditor(XYZ())
        case .squishy: AnyEditor(Squishy())
        case .replicate: AnyEditor(Replicate())
        case .funHouse: AnyEditor(FunHouse())
        case .quilt: AnyEditor(Quilt())
        case .googleFonts: AnyEditor(GoogleFontsEditor())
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
