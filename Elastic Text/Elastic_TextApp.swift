//
//  Elastic_TextApp.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

@main
struct Elastic_TextApp: App {
    init() {
        FontLoader.loadAll()
        FontRegistry.shared.loadLibrary()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
