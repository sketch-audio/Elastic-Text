//
//  Typesetter.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/23/25.
//

import CoreGraphics
import CoreText

struct ArrayPosition {
    let index: Int
    let count: Int
}

struct GlyphPosition {
    let char: ArrayPosition
    let line: ArrayPosition
}

typealias FontResolver = (_ position: GlyphPosition, _ t: CGFloat) -> CTFont

class Typesetter {
    
    enum TextMode {
        case left, center
    }
    
    private(set) var lines: [Line] = []
    private(set) var size: CGSize = .zero
    
    init(text: String, t: CGFloat, multiline: Bool = true, with fontResolver: FontResolver, leading: CGFloat = 0) {
        // Separate lines.
        let components = multiline ? text.components(separatedBy: "\\n") : [text]
        
        var sizeX: CGFloat = 0
        var sizeY: CGFloat = 0
        
        for (index, component) in components.enumerated() {
            // Create a line.
            let pos: ArrayPosition = .init(index: index, count: components.count)
            let line: Line = .init(position: pos, text: component, t: t, with: fontResolver)
            
            lines.append(line)
            
            sizeX = max(line.size.width, sizeX)
            sizeY += line.size.height
            sizeY += index == 0 ? 0 : leading * line.size.height
        }
        
        
        size = .init(width: sizeX, height: sizeY)
        
        // Rebake
        for (index, line) in lines.enumerated() {
            let isCenter = true
            let xOffset: CGFloat = isCenter ? (size.width - line.size.width) / 2 : 0
            
            let transform: CGAffineTransform =
                .identity
                .translatedBy(x: 0, y: -1 * CGFloat(index + 1) * line.size.height)
                .translatedBy(x: 0, y: -1 * CGFloat(index) * leading * line.size.height)
                .translatedBy(x: xOffset, y: line.typographicBounds.descent)
            
            line.rebake(with: transform)
        }
    }
    
    func draw(in context: CGContext, textMode: TextMode = .center, with map: ((CGPoint) -> CGPoint)? = nil) {
        context.saveGState()
        defer { context.restoreGState() }
        
        // Text is flipped
        context.scaleBy(x: 1.0, y: -1.0)
        
        let isCenter = textMode == .center
        let xStart: CGFloat = isCenter ? -size.width / 2 : 0
        let yStart: CGFloat = isCenter ? size.height / 2 : 0
        context.translateBy(x: xStart, y: yStart)
        
        for line in lines {
            // In text space, subtracting from y moves down!
            //context.translateBy(x: 0, y: -line.size.height)
            
            //let xOffset: CGFloat = isCenter ? (size.width - line.size.width) / 2 : 0
            //context.translateBy(x: xOffset, y: line.typographicBounds.descent)
            line.draw(in: context, with: map)
            //context.translateBy(x: -xOffset, y: -line.typographicBounds.descent)
        }
    }
    
    func drawRot(in context: CGContext, x: CGFloat, y: CGFloat, z: CGFloat) {
//        for glyph in glyphs {
//            glyph.drawRot(in: context, x: x, y: y, z: z)
//        }
    }
}
