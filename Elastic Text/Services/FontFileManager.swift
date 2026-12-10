//
//  FontFileManager.swift
//  Elastic Text
//

import CoreGraphics
import CoreText
import Foundation

class FontFileManager {
    static let shared = FontFileManager()

    private var fontsDirectory: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport.appendingPathComponent("ElasticText/Fonts", isDirectory: true)
    }

    private var manifestURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport.appendingPathComponent("ElasticText/library.json")
    }

    private init() {
        try? FileManager.default.createDirectory(at: fontsDirectory, withIntermediateDirectories: true)
    }

    func saveFont(data: Data, fileName: String) throws -> URL {
        let url = fontsDirectory.appendingPathComponent(fileName)
        try data.write(to: url)
        return url
    }

    func deleteFont(fileName: String) throws {
        let url = fontsDirectory.appendingPathComponent(fileName)
        try FileManager.default.removeItem(at: url)
    }

    func fontFileURL(for fileName: String) -> URL {
        fontsDirectory.appendingPathComponent(fileName)
    }

    /// Registers a font from a file URL and returns its PostScript name.
    func registerFont(at url: URL) throws -> String {
        guard let dataProvider = CGDataProvider(url: url as CFURL),
              let cgFont = CGFont(dataProvider) else {
            throw FontFileError.invalidFontFile
        }

        var error: Unmanaged<CFError>?
        if !CTFontManagerRegisterGraphicsFont(cgFont, &error) {
            // If already registered, that's fine
            if let cfError = error?.takeRetainedValue() {
                let nsError = cfError as Error as NSError
                if nsError.code != CTFontManagerError.alreadyRegistered.rawValue {
                    throw cfError
                }
            }
        }

        guard let postScriptName = cgFont.postScriptName as String? else {
            throw FontFileError.missingPostScriptName
        }

        return postScriptName
    }

    func loadManifest() throws -> [LibraryFont] {
        guard FileManager.default.fileExists(atPath: manifestURL.path) else {
            return []
        }
        let data = try Data(contentsOf: manifestURL)
        return try JSONDecoder().decode([LibraryFont].self, from: data)
    }

    func saveManifest(_ fonts: [LibraryFont]) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(fonts)
        let dir = manifestURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try data.write(to: manifestURL)
    }
}

enum FontFileError: Error, LocalizedError {
    case invalidFontFile
    case missingPostScriptName

    var errorDescription: String? {
        switch self {
        case .invalidFontFile: "The font file could not be read."
        case .missingPostScriptName: "The font has no PostScript name."
        }
    }
}
