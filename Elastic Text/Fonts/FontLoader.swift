//
//  FontLoader.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/6/25.
//

import SwiftUI
import Foundation

public class FontLoader {
    //
    public static func loadAll() {
        registerFont(named: "OrbitMaxenceDuterne-Regular", ext: "ttf")
    }
    
    //
    static func registerFont(named name: String, ext: String) {
        //
        let bundle: Bundle = .main
        
        guard let url = bundle.url(forResource: name, withExtension: ext),
              let dataProvider = CGDataProvider(url: url as CFURL),
              let font = CGFont(dataProvider) else {
            fatalError("Couldn't create font from filename: \(name).ttf")
        }
        
        var error: Unmanaged<CFError>?
        CTFontManagerRegisterGraphicsFont(font, &error)
    }
}
