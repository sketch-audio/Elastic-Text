//
//  FontRegistry.swift
//  Elastic Text
//

import Foundation

@Observable
class FontRegistry {
    static let shared = FontRegistry()

    private(set) var libraryFonts: [LibraryFont] = []

    var libraryFontNames: [String] {
        libraryFonts.map(\.postScriptName)
    }

    private let fileManager = FontFileManager.shared

    private init() {}

    func loadLibrary() {
        do {
            libraryFonts = try fileManager.loadManifest()
            for font in libraryFonts {
                let url = fileManager.fontFileURL(for: font.fileName)
                _ = try? fileManager.registerFont(at: url)
            }
        } catch {
            print("Failed to load font library: \(error)")
        }
    }

    func addFont(_ font: LibraryFont) {
        guard !libraryFonts.contains(where: { $0.id == font.id }) else { return }
        libraryFonts.append(font)
        try? fileManager.saveManifest(libraryFonts)
    }

    func removeFont(_ font: LibraryFont) {
        libraryFonts.removeAll { $0.id == font.id }
        try? fileManager.deleteFont(fileName: font.fileName)
        try? fileManager.saveManifest(libraryFonts)
    }
}
