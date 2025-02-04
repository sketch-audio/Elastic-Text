//
//  Line.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/23/25.
//

import CoreGraphics
import CoreText
import Foundation

struct TypographicBounds {
    let ascent: CGFloat
    let descent: CGFloat
    let leading: CGFloat
}

// MARK: - Line
class Line {
    
    private(set) var glyphs: [Glyph]
    private(set) var size: CGSize
    private(set) var typographicBounds: TypographicBounds
    
    init(position: ArrayPosition, text: String, t: CGFloat, with fontResolver: FontResolver) {
        // To be filled
        self.glyphs = []
        
        //
        let attributedLine = NSMutableAttributedString(string: text)
        
        var fonts: [CTFont] = []
        
        // Add attributes
        for (index, _) in text.enumerated() {
            let range: NSRange = .init(location: index, length: 1)
            
            let pos: ArrayPosition = .init(index: index, count: text.count)
            let font = fontResolver(.init(char: pos, line: position), t)
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font
            ]
            
            attributedLine.addAttributes(attributes, range: range)
            fonts.append(font)
        }
        
        // CoreText does typesetting so we get kerning.
        let ctLine = CTLineCreateWithAttributedString(attributedLine)
        
        // Go through runs to extract glyphs.
        let runs = CTLineGetGlyphRuns(ctLine) as! [CTRun]
        
        struct CTRunElement {
            let cgGlyph: CGGlyph
            let position: CGPoint
        }
        var elements: [CTRunElement] = []

        for run in runs {
            let glyphCount = CTRunGetGlyphCount(run)
            var cgGlyphs: [CGGlyph] = .init(repeating: 0, count: glyphCount)
            var positions: [CGPoint] = .init(repeating: .zero, count: glyphCount)
            
            CTRunGetGlyphs(run, .init(location: 0, length: 0), &cgGlyphs)
            CTRunGetPositions(run, .init(location: 0, length: 0), &positions)
            
            let runElements: [CTRunElement] = zip(cgGlyphs, positions).map { .init(cgGlyph: $0, position: $1) }
            elements.append(contentsOf: runElements)
        }
        
        let glyphs: [Glyph] = zip(elements, fonts).map {
            let pos: CGPoint = .init(x: $0.position.x, y: $0.position.y)
            return .init($0.cgGlyph, font: $1, position: pos)
        }
        self.glyphs.append(contentsOf: glyphs)
        
        // Get typographic bounds
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        var leading: CGFloat = 0
        let lineWidth = CTLineGetTypographicBounds(ctLine, &ascent, &descent, &leading)
        
        size = .init(width: lineWidth, height: ascent + descent + leading)
        typographicBounds = .init(ascent: ascent, descent: descent, leading: leading)
    }
    
    func draw(in context: CGContext, with map: ((CGPoint) -> CGPoint)? = nil) {
        for glyph in glyphs {
            glyph.draw(in: context, with: map)
        }
    }
    
    func rebake(with transform: CGAffineTransform) {
        for glyph in glyphs {
            glyph.rebake(with: transform)
        }
    }
}
