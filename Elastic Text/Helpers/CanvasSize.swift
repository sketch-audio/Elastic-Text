//
//  CanvasSize.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

enum CanvasSize: Int, CaseIterable, CustomStringConvertible, Identifiable {
    
    case square = 0, reel, portrait
    
    var size: CGSize {
        switch self {
        case .square:
                .init(width: 1080, height: 1080)
        case .reel:
                .init(width: 1080, height: 1920)
        case .portrait:
                .init(width: 1080, height: 1350)
        }
    }
    
    var aspectRatio: CGFloat {
        return size.width / size.height
    }
    
    // MARK: - CustomStringConvertible
    var description: String {
        switch self {
        case .square:
            "Square"
        case .reel:
            "Reel"
        case .portrait:
            "Portrait"
        }
    }
    
    // MARK: - Identifiable
    var id: Int {
        rawValue
    }
}
