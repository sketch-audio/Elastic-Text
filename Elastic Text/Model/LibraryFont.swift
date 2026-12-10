//
//  LibraryFont.swift
//  Elastic Text
//

import Foundation

struct LibraryFont: Codable, Identifiable, Hashable {
    let id: String
    let family: String
    let variant: String
    let postScriptName: String
    let fileName: String
    let dateAdded: Date
}
