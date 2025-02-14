//
//  CGPath+Extras.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/13/25.
//

import CoreGraphics

extension CGPath {
    func applying(_ transform: CGAffineTransform) -> CGPath {
        var _transform = transform
        return self.copy(using: &_transform) ?? self
    }
    
    func subdivided() -> CGPath {
        let newPath = CGMutablePath()
        var currentPoint: CGPoint?
        
        self.applyWithBlock { element in
            let type = element.pointee.type
            let points = element.pointee.points
            
            switch type {
            case .moveToPoint:
                let point = points[0]
                currentPoint = point
                newPath.move(to: point)
            case .addLineToPoint:
                let startPoint = currentPoint ?? .zero
                let endPoint = points[0]
                
                // Cubic Bézier
                let control1: CGPoint = .init(
                    x: startPoint.x * 2 / 3 + endPoint.x * 1 / 3,
                    y: startPoint.y * 2 / 3 + endPoint.y * 1 / 3
                )
                let control2: CGPoint = .init(
                    x: startPoint.x * 1 / 3 + endPoint.x * 2 / 3,
                    y: startPoint.y * 1 / 3 + endPoint.y * 2 / 3
                )
                newPath.addCurve(to: endPoint, control1: control1, control2: control2)
                
                // Quadratic Bézier
//                let control1: CGPoint = .midpoint(startPoint, endPoint)
//                newPath.addQuadCurve(to: endPoint, control: control1)
                
                currentPoint = endPoint
            case .addQuadCurveToPoint:
                let startPoint = currentPoint ?? .zero
                let controlPoint = points[0]
                let endPoint = points[1]
                
                let c1: CGPoint = .midpoint(startPoint, controlPoint)
                let c2: CGPoint = .midpoint(controlPoint, endPoint)
                let mid: CGPoint = .midpoint(c1, c2)
                
                newPath.addQuadCurve(to: mid, control: c1)
                newPath.addQuadCurve(to: endPoint, control: c2)
                currentPoint = endPoint
            case .addCurveToPoint:
                let startPoint = currentPoint ?? .zero
                let p1 = points[0]
                let p2 = points[1]
                let p3 = points[2]
                
                // Subdivide Bézier curve
                let mid1: CGPoint = .midpoint(startPoint, p1)
                let mid2: CGPoint = .midpoint(p1, p2)
                let mid3: CGPoint = .midpoint(p2, p3)
                let mid12: CGPoint = .midpoint(mid1, mid2)
                let mid23: CGPoint = .midpoint(mid2, mid3)
                let mid: CGPoint = .midpoint(mid12, mid23)
                
                newPath.addCurve(to: mid, control1: mid1, control2: mid12)
                newPath.addCurve(to: p3, control1: mid23, control2: mid3)
                
                currentPoint = p3
            case .closeSubpath:
                newPath.closeSubpath()
            @unknown default:
                break
            }
        }
        
        return newPath
    }
    
    func transformed(with map: Map2D) -> CGPath {
        let newPath = CGMutablePath()
        
        self.applyWithBlock { element in
            let type = element.pointee.type
            let points = element.pointee.points
            
            switch type {
            case .moveToPoint:
                let point = map(points[0])
                newPath.move(to: point)
            case .addLineToPoint:
                let point = map(points[0])
                newPath.addLine(to: point)
            case .addQuadCurveToPoint:
                let c1 = map(points[0])
                let end = map(points[1])
                newPath.addQuadCurve(to: end, control: c1)
            case .addCurveToPoint:
                let c1 = map(points[0])
                let c2 = map(points[1])
                let end = map(points[2])
                newPath.addCurve(to: end, control1: c1, control2: c2)
            case .closeSubpath:
                newPath.closeSubpath()
            @unknown default:
                break
            }
        }
        return newPath
    }
    
    func printDescription() {
        self.applyWithBlock { element in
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
