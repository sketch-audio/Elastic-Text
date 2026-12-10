//
//  FontLibraryView.swift
//  Elastic Text
//

import SwiftUI

struct FontLibraryView: View {
    @Environment(\.dismiss) private var dismiss
    private let registry = FontRegistry.shared

    var body: some View {
        NavigationStack {
            Group {
                if registry.libraryFonts.isEmpty {
                    ContentUnavailableView(
                        "No Fonts",
                        systemImage: "textformat",
                        description: Text("Add fonts from the Google Fonts browser.")
                    )
                } else {
                    List {
                        ForEach(registry.libraryFonts) { font in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(font.family)
                                        .font(.headline)
                                    Text(font.postScriptName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button(role: .destructive) {
                                    registry.removeFont(font)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Font Library")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 400, minHeight: 400)
        #endif
    }
}
