//
//  Typesetter.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/23/25.
//

import CoreGraphics
import CoreText

class Typesetter {
    
    private(set) var lines: [Line] = []
    private(set) var size: CGSize = .zero
    
    init(text: String, t: CGFloat, with fontResolver: FontResolver, multiline: Bool = true, tracking: CGFloat = 0, leading: CGFloat = 0, alignment: TextAlignment = .left) {
        // Separate line texts.
        let lineTexts = multiline ? text.components(separatedBy: "\\n") : [text]
        let numLines = lineTexts.count
        
        // Set lines and determine our size.
        var sizeX: CGFloat = 0
        var sizeY: CGFloat = 0
        
        for i in 0..<numLines {
            //
            let text = lineTexts[i]
            let line: Line = .init(tag: i, text: text, t: t, with: fontResolver, tracking: tracking)
            
            lines.append(line)
            
            sizeX = max(line.size.width, sizeX)
            sizeY += line.size.height
            sizeY += i > 0 ? leading * line.size.height : 0
        }
        
        size = .init(width: sizeX, height: sizeY)
        
        // Translate lines.
        var yOffset: CGFloat = 0
        
        for line in lines {
            // Get horizontal offset for line.
            let xOffset: CGFloat = switch alignment {
            case .left: 0
            case .center: (size.width - line.size.width) / 2
            case .right: size.width - line.size.width
            }
            
            // Translation for line.
            let transform: CGAffineTransform = .init(translationX: xOffset, y: yOffset)
            
            // Rebake paths with transform.
            line.bake(with: transform)
            
            // Accumulate line height, leading.
            yOffset += line.size.height * (1 + leading)
        }
    }
    
    func draw(in context: CGContext, rectMode: CGContext.RectMode = .center, with map: Map2D? = nil, debug: Bool = false) {
        context.saveGState()
        defer { context.restoreGState() }
        
        // Do translation for rect mode.
        typealias CGFloatPair = (CGFloat, CGFloat)
        let (xStart, yStart): CGFloatPair = switch rectMode {
        case .corner: (0, 0)
        case .center: (-size.width / 2, -size.height / 2)
        }
        context.translateBy(x: xStart, y: yStart)
        
        // Draw lines.
        for line in lines {
            line.draw(in: context, with: map, debug: debug)
        }
    }
    
    func draw(in context: CGContext, along alongPath: CGPath, debug: Bool = false) {
        context.saveGState()
        defer { context.restoreGState() }
        
        for line in lines {
            line.draw(in: context, along: alongPath, debug: debug)
        }
    }
}

// MARK: - TextAlignment

enum TextAlignment: Int, CaseIterable, CustomStringConvertible {
    case left = 0, center, right
    
    var description: String {
        return switch self {
        case .left:
            "Left"
        case .center:
            "Center"
        case .right:
            "Right"
        }
    }
    
    static var descriptions: [String] {
        return Self.allCases.map { $0.description }
    }
}
