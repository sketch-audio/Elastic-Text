//
//  String+Helpers.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import Foundation

extension String {
    func camelCase() -> String {
        let words = self
            .trimmingCharacters(in: .whitespacesAndNewlines) // Trim spaces
            .components(separatedBy: CharacterSet.alphanumerics.inverted) // Split by non-alphanumeric
            .filter { !$0.isEmpty } // Remove empty components

        guard let firstWord = words.first?.lowercased() else { return "" }

        let camelCasedWords = words.dropFirst().map { word in
            word.prefix(1).uppercased() + word.dropFirst().lowercased()
        }

        return firstWord + camelCasedWords.joined()
    }
}
