//
//  GoogleFontsBrowserView.swift
//  Elastic Text
//

import SwiftUI

struct GoogleFontsBrowserView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var fontFamilies: [GoogleFontFamily] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var downloadingFamilies: Set<String> = []
    @State private var selectedCategory: String = "all"

    private let categories = ["all", "sans-serif", "serif", "display", "handwriting", "monospace"]
    private let registry = FontRegistry.shared

    var filteredFamilies: [GoogleFontFamily] {
        var result = fontFamilies

        if selectedCategory != "all" {
            result = result.filter { $0.category == selectedCategory }
        }

        if !searchText.isEmpty {
            result = result.filter { $0.family.localizedCaseInsensitiveContains(searchText) }
        }

        return result
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search and filter bar
                VStack(spacing: 8) {
                    TextField("Search fonts...", text: $searchText)
                        .textFieldStyle(.roundedBorder)

                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category == "all" ? "All" : category.capitalized)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding()

                // Font list
                if isLoading {
                    Spacer()
                    ProgressView("Loading fonts...")
                    Spacer()
                } else if let errorMessage {
                    Spacer()
                    VStack(spacing: 8) {
                        Text("Error")
                            .font(.headline)
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                        Button("Retry") {
                            Task { await loadFonts() }
                        }
                    }
                    Spacer()
                } else {
                    List(filteredFamilies) { family in
                        FontFamilyRow(
                            family: family,
                            isDownloading: downloadingFamilies.contains(family.family),
                            isInLibrary: registry.libraryFonts.contains { $0.family == family.family },
                            onDownload: { Task { await downloadFont(family) } }
                        )
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Google Fonts")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task { await loadFonts() }
        }
        #if os(macOS)
        .frame(minWidth: 500, minHeight: 600)
        #endif
    }

    private func loadFonts() async {
        isLoading = true
        errorMessage = nil
        do {
            fontFamilies = try await GoogleFontsService.shared.fetchFontList()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func downloadFont(_ family: GoogleFontFamily) async {
        guard let regularURL = family.files["regular"] ?? family.files.values.first else { return }

        downloadingFamilies.insert(family.family)
        defer { downloadingFamilies.remove(family.family) }

        do {
            let data = try await GoogleFontsService.shared.downloadFont(from: regularURL)
            let fileName = "\(family.family.replacingOccurrences(of: " ", with: "-"))-regular.ttf"
            let fileURL = try FontFileManager.shared.saveFont(data: data, fileName: fileName)
            let postScriptName = try FontFileManager.shared.registerFont(at: fileURL)

            let libraryFont = LibraryFont(
                id: family.family,
                family: family.family,
                variant: "regular",
                postScriptName: postScriptName,
                fileName: fileName,
                dateAdded: Date()
            )
            registry.addFont(libraryFont)
        } catch {
            print("Failed to download \(family.family): \(error)")
        }
    }
}

// MARK: - Font Family Row

struct FontFamilyRow: View {
    let family: GoogleFontFamily
    let isDownloading: Bool
    let isInLibrary: Bool
    let onDownload: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(family.family)
                    .font(.headline)
                HStack(spacing: 6) {
                    Text(family.category)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(family.variants.count) variant\(family.variants.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer()

            if isDownloading {
                ProgressView()
                    .controlSize(.small)
            } else if isInLibrary {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Button(action: onDownload) {
                    Image(systemName: "arrow.down.circle")
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, 4)
    }
}
