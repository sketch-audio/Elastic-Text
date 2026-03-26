//
//  Line.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/23/25.
//

import CoreGraphics
import CoreText
import Foundation

class Line {
    
    private let tag: Int
    private let text: String
    
    private(set) var glyphs: [Glyph]
    
    private(set) var position: CGPoint
    private(set) var size: CGSize
    private(set) var typographicBounds: TypographicBounds
    
    init(tag: Int, text: String, t: CGFloat, with fontResolver: FontResolver, tracking: CGFloat = 0) {
        //
        self.tag = tag
        self.text = text
        
        //
        let attributedString = NSMutableAttributedString(string: text)
        let numGlyphs = text.count
        
        var fonts: [CTFont] = []
        
        // Add attributes
        for i in 0..<numGlyphs {
            // Resolve font for glyph.
            let range: NSRange = .init(location: i, length: 1)
            let font = fontResolver(.init(char: i, line: tag), t)
            
            // Set attributes
            let attributes: [NSAttributedString.Key: Any] = [.font: font]
            attributedString.addAttributes(attributes, range: range)
            
            // Retain font.
            fonts.append(font)
        }
        
        // CoreText does typesetting so we get kerning.
        let line: CTLine = .create(with: attributedString)
        
        let positions = line.positions // Untracked, relative to baseline.
        let cgGlyphs = line.cgGlyphs // If there are ligatures, this will not have the same size as numGlyphs!!!
        
        // Generate the flip transform for this line.
        let flipTransform: CGAffineTransform = .identity
            .translatedBy(x: 0, y: line.ascent)
            .scaledBy(x: 1, y: -1)
        
        // Extract the glyphs.
        self.glyphs = []
        for i in 0..<cgGlyphs.count {
            //
            let cgGlyph = cgGlyphs[i]
            let font = fonts[i] // Will be misaligned after ligatures.
            
            // This position is in the flipped space.
            let position = positions[i]
            
            // Apply tracking
            let trackingOffset = CGFloat(i) * tracking
            let trackedPosition: CGPoint = .init(
                x: position.x + trackingOffset,
                y: position.y
            )
            
            glyphs.append(.init(font: font, glyph: cgGlyph, baselineRelativePosition: trackedPosition, flipTransform: flipTransform))
        }
        
        // Since we're doing tracking manually, we need to compute our size and typographic bounds here.
        let untrackedBounds = line.typographicBounds
        let totalTracking = CGFloat(numGlyphs - 1) * tracking
        
        let totalWidth = untrackedBounds.width + totalTracking
        let totalHeight = untrackedBounds.ascent + untrackedBounds.descent + untrackedBounds.leading
        
        // Position may be translated later by "rebake"
        position = .zero
        size = .init(width: totalWidth, height: totalHeight)
        typographicBounds = .init(
            width: totalWidth,
            ascent: untrackedBounds.ascent,
            descent: untrackedBounds.descent,
            leading: untrackedBounds.leading
        )
    }
    
    func draw(in context: CGContext, with map: ((CGPoint) -> CGPoint)? = nil, debug: Bool = false) {
        //
        if debug {
            showDebugInfo(in: context)
        }
        
        //
        for glyph in glyphs {
            glyph.draw(in: context, with: map, debug: debug)
        }
    }
    
    func draw(in context: CGContext, along alongPath: CGPath, debug: Bool = false) {
        for glyph in glyphs {
            glyph.draw(in: context, along: alongPath, debug: debug)
        }
    }
    
    func bake(with transform: CGAffineTransform) {
        position = .init(x: transform.tx, y: transform.ty) // Set line position.
        for glyph in glyphs {
            glyph.bake(with: transform) // Reset and translate glyphs.
        }
    }
}

// MARK: - Debug

extension Line {
    //
    private func showDebugInfo(in context: CGContext) {
        context.saveGState()
        defer { context.restoreGState() }
        
        // Line bounding box.
        let rect: CGRect = .init(x: position.x, y: position.y, width: size.width, height: size.height)
        context.setStrokeColor(.red)
        context.stroke(rect, width: 4)
        
        // Line text baseline.
        let width = typographicBounds.width
        let baseline = position.y + typographicBounds.ascent
        context.move(to: .init(x: position.x, y: baseline))
        context.addLine(to: .init(x: position.x + width, y: baseline))
        context.setStrokeColor(.black)
        context.strokePath()
    }
}
