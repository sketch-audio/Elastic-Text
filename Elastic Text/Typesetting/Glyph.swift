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
    
    func draw(in context: CGContext, along alongPath: CGPath, debug: Bool = false) {
        context.saveGState()
        defer { context.restoreGState() }
        
        guard let path else { return }
        
        let dx = position.x + opticalBounds.width / 2
        guard let (point, theta) = advanceAlongFlattenedPath(alongPath, distance: dx) else { return }
        
        // Move and rotate.
        context.translateBy(x: point.x, y: point.y)
        context.rotate(by: theta)
        
        // Readjust cursor position.
        context.translateBy(x: -dx, y: -position.y) // Baking adjusts y-position
        
        context.addPath(path)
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

// MARK: - Advance distance

/// Advances a linear distance along a flattened CGPath and returns the point and slope at that position.
/// Processes the path in a single pass using apply, avoiding array allocation.
/// - Parameters:
///   - path: A CGPath assumed to be flattened (only line segments).
///   - distance: The linear distance to advance along the path.
/// - Returns: A tuple containing the point (CGPoint) and slope (CGPoint, as a normalized tangent vector) at the specified distance.
///   If the distance exceeds the path length, returns the endpoint and its segment’s slope. Returns nil if no valid segments.
func advanceAlongFlattenedPath(_ path: CGPath, distance: CGFloat) -> (point: CGPoint, slope: CGFloat)? {
    
    var result: (CGPoint, CGFloat)? = nil
    var currentPoint: CGPoint? = nil
    var remaining: CGFloat = distance
    
    path.applyWithBlock { element in
        let type = element.pointee.type
        let points = element.pointee.points
        
        switch type {
        case .moveToPoint:
            currentPoint = points[0]
            
//            if result == nil {
//                result = (points[0], 0)
//            }
            
        case .addLineToPoint:
            guard let start = currentPoint else { break }
            let end = points[0]
            let dx = start.x - end.x
            let dy = start.y - end.y
            let d = sqrt(dx * dx + dy * dy)
            
            if remaining <= d {
                let t = remaining / d
                let interp: CGPoint = .lerp(from: start, to: end, t: t)
                let theta: CGFloat = atan2(end.y - start.y, end.x - start.x)
                
                if result == nil {
                    result = (interp, theta)
                }
            } else {
                remaining -= d
            }
            
            currentPoint = points[0]
            
        case .closeSubpath:
            currentPoint = nil
            
        default:
            break // Ignore non-flattened elements
        }
    }
    
    
    return result
}

// Helper to normalize a vector
func normalize(_ vector: CGPoint) -> CGPoint {
    let length = hypot(vector.x, vector.y)
    return length > 0 ? CGPoint(x: vector.x / length, y: vector.y / length) : vector
}

extension CGPoint {
    static func lerp(from start: CGPoint, to end: CGPoint, t: CGFloat) -> CGPoint {
        return CGPoint(
            x: start.x + (end.x - start.x) * t,
            y: start.y + (end.y - start.y) * t
        )
    }
}
