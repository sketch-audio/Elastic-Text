//
//  Glyph.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/12/25.
//

import CoreGraphics
import CoreText

// MARK: - Glyph
class Glyph {
    
    private(set) var ctFont: CTFont
    private(set) var cgGlyph: CGGlyph
    private(set) var position: CGPoint
    private(set) var path: CGPath? // "baked"
    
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
        
        var transform: CGAffineTransform = .init(translationX: position.x, y: position.y)
        path = CTFontCreatePathForGlyph(ctFont, cgGlyph, &transform)
    }
    
    func rebake(with transform: CGAffineTransform) {
        var tx = transform.translatedBy(x: position.x, y: position.y)
        path = CTFontCreatePathForGlyph(ctFont, cgGlyph, &tx)
    }
    
    func draw(in context: CGContext, with map: ((CGPoint) -> CGPoint)? = nil) {
        if let path {
            // ...
            let mapped = if let map {
                transformPath(path: subdivide(path: path), transform: map)
            } else {
                path
            }
            
            context.addPath(mapped)
            //context.setFillColor(.black)
            context.drawPath(using: .fillStroke)
        }
//        if let path = CTFontCreatePathForGlyph(ctFont, cgGlyph, nil) {
//            context.translateBy(x: position.x, y: position.y)
//            context.addPath(path)
//            context.setFillColor(.black)
//            context.drawPath(using: .fill)
//            context.translateBy(x: -position.x, y: -position.y)
//        }
    }
    
//    func drawRot(in context: CGContext, x: CGFloat, y: CGFloat, z: CGFloat) {
//        if let path = CTFontCreatePathForGlyph(ctFont, cgGlyph, nil) {
//            let pos = translatePointByRotation(point: position, angleX: x, angleY: y, angleZ: z)
//            let rot = transformCGPath(path, angleX: x, angleY: y, angleZ: z)
//            
//            // Set up the drawing context
//            context.setLineWidth(2)
//            context.setStrokeColor(NSColor.blue.cgColor)
//            context.setFillColor(NSColor.clear.cgColor)
//            
//            // Add the transformed path to the context
//            context.translateBy(x: pos.x, y: pos.y)
//            context.addPath(rot)
//            
//            // Draw the path
//            context.drawPath(using: .stroke)
//            context.translateBy(x: -pos.x, y: -pos.y)
//        }
//    }
}

/// Rotates and projects a CGPath
/// - Parameters:
///   - path: The original `CGPath`
///   - angleX: Rotation angle around the X-axis (in radians)
///   - angleY: Rotation angle around the Y-axis (in radians)
///   - angleZ: Rotation angle around the Z-axis (in radians)
/// - Returns: A new `CGPath` after applying the 3D transformation and projection
func transformCGPath(_ path: CGPath, angleX: CGFloat, angleY: CGFloat, angleZ: CGFloat, fov: CGFloat = 500, distance: CGFloat = 1000) -> CGPath {
    let transformedPath = CGMutablePath()
    
    // Define 3D rotation matrices
    let rotationX: [[CGFloat]] = [
        [1, 0, 0],
        [0, cos(angleX), -sin(angleX)],
        [0, sin(angleX), cos(angleX)]
    ]
    
    let rotationY: [[CGFloat]] = [
        [cos(angleY), 0, sin(angleY)],
        [0, 1, 0],
        [-sin(angleY), 0, cos(angleY)]
    ]
    
    let rotationZ: [[CGFloat]] = [
        [cos(angleZ), -sin(angleZ), 0],
        [sin(angleZ), cos(angleZ), 0],
        [0, 0, 1]
    ]
    
    // Matrix multiplication function
    func multiply(_ matrix: [[CGFloat]], _ vector: [CGFloat]) -> [CGFloat] {
        return [
            matrix[0][0] * vector[0] + matrix[0][1] * vector[1] + matrix[0][2] * vector[2],
            matrix[1][0] * vector[0] + matrix[1][1] * vector[1] + matrix[1][2] * vector[2],
            matrix[2][0] * vector[0] + matrix[2][1] * vector[1] + matrix[2][2] * vector[2]
        ]
    }
    
    // Helper to apply rotation
    func rotate3D(point: CGPoint) -> CGPoint {
        var vector = [point.x, point.y, 0.0] // Embed 2D point into 3D
        
        // Apply rotations
        vector = multiply(rotationX, vector)
        vector = multiply(rotationY, vector)
        vector = multiply(rotationZ, vector)
        
        // Project back to 2D (ignore z-coordinate)
        return CGPoint(x: vector[0], y: vector[1])
    }
    
    // Apply transformation to all points in the path
    path.applyWithBlock { element in
        switch element.pointee.type {
        case .moveToPoint:
            let point = rotate3D(point: element.pointee.points[0])
            transformedPath.move(to: point)
        case .addLineToPoint:
            let point = rotate3D(point: element.pointee.points[0])
            transformedPath.addLine(to: point)
        case .addQuadCurveToPoint:
            let control = rotate3D(point: element.pointee.points[0])
            let end = rotate3D(point: element.pointee.points[1])
            transformedPath.addQuadCurve(to: end, control: control)
        case .addCurveToPoint:
            let control1 = rotate3D(point: element.pointee.points[0])
            let control2 = rotate3D(point: element.pointee.points[1])
            let end = rotate3D(point: element.pointee.points[2])
            transformedPath.addCurve(to: end, control1: control1, control2: control2)
        case .closeSubpath:
            transformedPath.closeSubpath()
        @unknown default:
            break
        }
    }
    
    return transformedPath
}

/// Translates a 2D point using the same rotation angles applied in 3D space
/// - Parameters:
///   - point: The point to be translated (2D)
///   - angleX: Rotation angle around the X-axis (in radians)
///   - angleY: Rotation angle around the Y-axis (in radians)
///   - angleZ: Rotation angle around the Z-axis (in radians)
/// - Returns: The translated 2D point after the same 3D rotations
func translatePointByRotation(point: CGPoint, angleX: CGFloat, angleY: CGFloat, angleZ: CGFloat, fov: CGFloat = 500, distance: CGFloat = 1000) -> CGPoint {
    // Embed 2D point into 3D (set z = 0)
    var vector = [point.x, point.y, 0.0]
    
    // Define 3D rotation matrices
    let rotationX: [[CGFloat]] = [
        [1, 0, 0],
        [0, cos(angleX), -sin(angleX)],
        [0, sin(angleX), cos(angleX)]
    ]
    
    let rotationY: [[CGFloat]] = [
        [cos(angleY), 0, sin(angleY)],
        [0, 1, 0],
        [-sin(angleY), 0, cos(angleY)]
    ]
    
    let rotationZ: [[CGFloat]] = [
        [cos(angleZ), -sin(angleZ), 0],
        [sin(angleZ), cos(angleZ), 0],
        [0, 0, 1]
    ]
    
    // Matrix multiplication function
    func multiply(_ matrix: [[CGFloat]], _ vector: [CGFloat]) -> [CGFloat] {
        return [
            matrix[0][0] * vector[0] + matrix[0][1] * vector[1] + matrix[0][2] * vector[2],
            matrix[1][0] * vector[0] + matrix[1][1] * vector[1] + matrix[1][2] * vector[2],
            matrix[2][0] * vector[0] + matrix[2][1] * vector[1] + matrix[2][2] * vector[2]
        ]
    }
    
    // Apply rotations in 3D space
    vector = multiply(rotationX, vector)
    vector = multiply(rotationY, vector)
    vector = multiply(rotationZ, vector)
    
    // Project back to 2D (ignore z-coordinate)
    return CGPoint(x: vector[0], y: vector[1])
}

func printCGPath(_ path: CGPath) {
    path.applyWithBlock { element in
        let type = element.pointee.type
        let points = element.pointee.points
        
        switch type {
        case .moveToPoint:
            print("Move to: \(points[0])")
        case .addLineToPoint:
            print("Line to: \(points[0])")
        case .addQuadCurveToPoint:
            print("Quad curve to: \(points[1]), control: \(points[0])")
        case .addCurveToPoint:
            print("Cubic curve to: \(points[2]), control1: \(points[0]), control2: \(points[1])")
        case .closeSubpath:
            print("Close path")
        @unknown default:
            print("Unknown path element")
        }
    }
}
