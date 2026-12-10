//
//  GoogleFontsService.swift
//  Elastic Text
//

import Foundation

// MARK: - API Response Models

struct GoogleFontsResponse: Codable {
    let items: [GoogleFontFamily]
}

struct GoogleFontFamily: Codable, Identifiable {
    let family: String
    let variants: [String]
    let files: [String: String]
    let category: String

    var id: String { family }

    enum CodingKeys: String, CodingKey {
        case family, variants, files, category
    }
}

// MARK: - Service

class GoogleFontsService {
    static let shared = GoogleFontsService()

    private var cachedFamilies: [GoogleFontFamily]?
    private let session = URLSession.shared

    private init() {}

    func fetchFontList() async throws -> [GoogleFontFamily] {
        if let cached = cachedFamilies {
            return cached
        }

        let key = APIKeys.googleFonts
        guard var components = URLComponents(string: "https://www.googleapis.com/webfonts/v1/webfonts") else {
            throw GoogleFontsError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "key", value: key),
            URLQueryItem(name: "sort", value: "popularity")
        ]
        guard let url = components.url else {
            throw GoogleFontsError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw GoogleFontsError.requestFailed
        }

        let decoded = try JSONDecoder().decode(GoogleFontsResponse.self, from: data)
        cachedFamilies = decoded.items
        return decoded.items
    }

    func downloadFont(from urlString: String) async throws -> Data {
        // Google Fonts API returns http URLs — upgrade to https
        let httpsString = urlString.replacingOccurrences(of: "http://", with: "https://")
        guard let url = URL(string: httpsString) else {
            throw GoogleFontsError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw GoogleFontsError.downloadFailed
        }

        return data
    }
}

enum GoogleFontsError: Error, LocalizedError {
    case invalidURL
    case requestFailed
    case downloadFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL: "Invalid URL."
        case .requestFailed: "Failed to fetch font list."
        case .downloadFailed: "Failed to download font file."
        }
    }
}
