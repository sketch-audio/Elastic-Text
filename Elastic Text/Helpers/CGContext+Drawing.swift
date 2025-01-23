//
//  CGContext+Drawing.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/15/25.
//

import CoreGraphics

extension CGContext {
    
    enum RectMode {
        case corner, center
    }
    
    func background(_ cgColor: CGColor, size: CGSize) {
        saveGState()
        defer { restoreGState() }
        setFillColor(cgColor)
        fill([
            .init(origin: .zero, size: .init(width: size.width, height: size.height))
        ])
    }
    
    func run(with transform: CGAffineTransform, _ block: (CGContext) -> Void) {
        concatenate(transform)
        block(self)
        concatenate(transform.inverted())
    }
    
    func rect(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, mode: RectMode = .corner) {
        switch mode {
        case .corner:
            let rect: CGRect = .init(x: x, y: y, width: w, height: h)
            fill([rect])
        case .center:
            let rect: CGRect = .init(x: x - w / 2, y: y - h / 2, width: w, height: h)
            fill([rect])
        }
    }
}


// MARK: - Path Subdivision
func subdivide(path: CGPath) -> CGMutablePath {
    let newPath = CGMutablePath()
    var currentPoint: CGPoint?
    
    path.applyWithBlock { element in
        switch element.pointee.type {
        case .moveToPoint:
            let point = element.pointee.points[0]
            currentPoint = point
            newPath.move(to: point)
        case .addLineToPoint:
            let startPoint = currentPoint ?? .zero
            let endPoint = element.pointee.points[0]
            
            // Convert line to a Bézier curve
            let control1 = CGPoint(
                x: startPoint.x * 0.66667 + endPoint.x * 0.33333,
                y: startPoint.y * 0.66667 + endPoint.y * 0.33333
            )
            let control2 = CGPoint(
                x: startPoint.x * 0.33333 + endPoint.x * 0.66667,
                y: startPoint.y * 0.33333 + endPoint.y * 0.66667
            )
            newPath.addCurve(to: endPoint, control1: control1, control2: control2)
            
            currentPoint = endPoint
        case .addQuadCurveToPoint:
            let startPoint = currentPoint ?? .zero
            let controlPoint = element.pointee.points[0]
            let endPoint = element.pointee.points[1]
            
            let c1 = midpoint(startPoint, controlPoint)
            let c2 = midpoint(controlPoint, endPoint)
            let pp = midpoint(c1, c2)
            
            newPath.addQuadCurve(to: pp, control: c1)
            newPath.addQuadCurve(to: endPoint, control: c2)
            currentPoint = endPoint

        case .addCurveToPoint:
            let startPoint = currentPoint ?? .zero
            let p1 = element.pointee.points[0]
            let p2 = element.pointee.points[1]
            let p3 = element.pointee.points[2]
            
            // Subdivide Bézier curve
            let mid1 = midpoint(startPoint, p1)
            let mid2 = midpoint(p1, p2)
            let mid3 = midpoint(p2, p3)
            let mid12 = midpoint(mid1, mid2)
            let mid23 = midpoint(mid2, mid3)
            let finalMid = midpoint(mid12, mid23)
            
            // First half of the curve
            newPath.addCurve(to: finalMid, control1: mid1, control2: mid12)
            
            // Second half of the curve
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

// MARK: - Path Transformation
func transformPath(path: CGPath, transform: (CGPoint) -> CGPoint) -> CGMutablePath {
    let newPath = CGMutablePath()
    
    path.applyWithBlock { element in
        switch element.pointee.type {
        case .moveToPoint:
            let point = transform(element.pointee.points[0])
            newPath.move(to: point)
        case .addLineToPoint:
            let point = transform(element.pointee.points[0])
            newPath.addLine(to: point)
        case .addQuadCurveToPoint:
            let c1 = transform(element.pointee.points[0])
            let end = transform(element.pointee.points[1])
            newPath.addQuadCurve(to: end, control: c1)
        case .addCurveToPoint:
            let c1 = transform(element.pointee.points[0])
            let c2 = transform(element.pointee.points[1])
            let end = transform(element.pointee.points[2])
            newPath.addCurve(to: end, control1: c1, control2: c2)
        case .closeSubpath:
            newPath.closeSubpath()
        @unknown default:
            break
        }
    }
    return newPath
}

// MARK: - Helper Functions
func midpoint(_ p1: CGPoint, _ p2: CGPoint) -> CGPoint {
    return CGPoint(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2)
}
