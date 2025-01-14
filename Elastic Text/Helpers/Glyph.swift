//
//  Glyph.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/12/25.
//

import Cocoa

class TextSetter {
    
    let text: String
    let fontProvider: (Int, Int) -> CTFont
    private(set) var glyphs: [Glyph]
    
    init(text: String, fontProvider: @escaping (Int, Int) -> CTFont) {
        self.text = text
        self.fontProvider = fontProvider
        self.glyphs = []
        
        let lines = text.components(separatedBy: "\\n")
        var yOff: CGFloat = 0
        
        for line in lines {
            //
            let attributedLine = NSMutableAttributedString(string: line)
            
            var fonts: [CTFont] = []
            
            // Add attributes
            for (index, _) in line.enumerated() {
                let range: NSRange = .init(location: index, length: 1)
                let font = fontProvider(0, 0)
                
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
                let pos: CGPoint = .init(x: $0.position.x, y: $0.position.y + yOff)
                return .init($0.cgGlyph, font: $1, position: pos)
            }
            self.glyphs.append(contentsOf: glyphs)
            
            // Get typographic bounds
            var ascent: CGFloat = 0
            var descent: CGFloat = 0
            var leading: CGFloat = 0
            CTLineGetTypographicBounds(ctLine, &ascent, &descent, &leading)
            yOff -= (ascent + descent + leading)
        }
    }
    
    func draw(in context: CGContext) {
        for glyph in glyphs {
            glyph.draw(in: context)
        }
    }
}

class Glyph {
    
    private(set) var ctFont: CTFont
    private(set) var cgGlyph: CGGlyph
    private(set) var position: CGPoint
    
    var advances: CGSize {
        var advances: CGSize = .zero
        CTFontGetAdvancesForGlyphs(ctFont, .default, &cgGlyph, &advances, 1)
        return advances
    }
    
    var opticalBounds: CGRect {
        var rect: CGRect = .zero
        CTFontGetOpticalBoundsForGlyphs(ctFont, &cgGlyph, &rect, 1, 0)
        return rect
    }
    
    var boundingRect: CGRect {
        var rect: CGRect = .zero
        CTFontGetBoundingRectsForGlyphs(ctFont, .default, &cgGlyph, &rect, 1)
        return rect
    }
    
    var caret: CGFloat {
        var caret: CGFloat = 0
        CTFontGetLigatureCaretPositions(ctFont, cgGlyph, &caret, 1)
        return caret
    }
    
    init(_ glyph: CGGlyph, font: CTFont, position: CGPoint) {
        ctFont = font
        cgGlyph = glyph
        self.position = position
    }
    
    func draw(in context: CGContext) {
        CTFontDrawGlyphs(ctFont, &cgGlyph, &position, 1, context)
    }
}
