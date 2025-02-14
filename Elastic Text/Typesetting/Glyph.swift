//
//  Glyph.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/12/25.
//

import CoreGraphics
import CoreText

class Glyph {
    //
    private let font: CTFont
    private let glyph: CGGlyph
    private let baselineRelativePosition: CGPoint
    private let flipTransform: CGAffineTransform
    
    private(set) var position: CGPoint = .zero
    private(set) var path: CGPath? = nil
    
    init(font: CTFont, glyph: CGGlyph, baselineRelativePosition: CGPoint, flipTransform: CGAffineTransform) {
        self.font = font
        self.glyph = glyph
        self.baselineRelativePosition = baselineRelativePosition
        self.flipTransform = flipTransform
        reset() // Generate unflipped path.
    }
    
    func reset() {
        // Generate translated path in flipped space.
        var transform: CGAffineTransform = .init(translationX: baselineRelativePosition.x, y: baselineRelativePosition.y)
        let flippedPath = CTFontCreatePathForGlyph(font, glyph, &transform)
        
        // Unflipped position and path.
        position = baselineRelativePosition.applying(flipTransform)
        path = flippedPath?.applying(flipTransform)
    }
    
    func bake(with transform: CGAffineTransform) {
        reset()
        position = position.applying(transform)
        path = path?.applying(transform)
    }
    
    func draw(in context: CGContext, with map: Map2D? = nil, debug: Bool = false) {
        //
        guard let path else { return }
        
        if let map {
            let subdivided = path.subdivided()
            let transformed = subdivided.transformed(with: map)
            context.addPath(transformed)
        } else {
            context.addPath(path)
        }
        context.drawPath(using: .fillStroke)
        
        if debug {
            showDebugInfo(in: context)
        }
    }
}

// MARK: - Computed

extension Glyph {
    ///
    var opticalBounds: CGRect {
        var _glyph = glyph
        var rect: CGRect = .zero
        CTFontGetOpticalBoundsForGlyphs(font, &_glyph, &rect, 1, 0)
        return rect
    }
    
    ///
    var boundingRect: CGRect {
        var _glyph = glyph
        var rect: CGRect = .zero
        CTFontGetBoundingRectsForGlyphs(font, .default, &_glyph, &rect, 1)
        return rect
    }
}

// MARK: - Debug

extension Glyph {
    ///
    private func showDebugInfo(in context: CGContext) {
        context.saveGState()
        defer { context.restoreGState() }
        
        // Glyph optical bounds bounding box.
        let opticalBoundsBoundingBox: CGRect = .init(
            x: position.x + opticalBounds.minX,
            y: position.y - opticalBounds.maxY,
            width: opticalBounds.width,
            height: opticalBounds.height
        )
        context.setStrokeColor(.blue)
        context.stroke(opticalBoundsBoundingBox, width: 1)
        
        // Glyph path bounding box.
        let pathBoundingBox: CGRect = .init(
            x: position.x + boundingRect.minX,
            y: position.y - boundingRect.maxY,
            width: boundingRect.width,
            height: boundingRect.height
        )
        context.setStrokeColor(.green)
        context.stroke(pathBoundingBox, width: 1)
        
        // Glyph origin.
        let r: CGFloat = 4
        let rect: CGRect = .init(x: position.x - r, y: position.y - r, width: 2 * r, height: 2 * r)
        context.setFillColor(.red)
        context.fillEllipse(in: rect)
    }
}
