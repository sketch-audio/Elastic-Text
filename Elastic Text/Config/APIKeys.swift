//
//  APIKeys.swift
//  Elastic Text
//

import Foundation

enum APIKeys {
    // To use Google Fonts, add Secrets.plist to the Config folder with your key
    // under "GoogleFontsAPIKey". Git ignores that file.
    static let googleFonts: String = {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
              let secrets = NSDictionary(contentsOf: url),
              let key = secrets["GoogleFontsAPIKey"] as? String else {
            return ""
        }
        return key
    }()
}
