//
//  CGPath+Extras.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/13/25.
//

import CoreGraphics

// TODO: - https://minus-ze.ro/flattening-bezier-curves-and-arcs.js

#if canImport(UIKit)
import UIKit
extension CGPath {
    func reversed() -> CGPath {
        return UIBezierPath(cgPath: self).reversing().cgPath
    }
}
#elseif canImport(AppKit)
import AppKit
extension CGPath {
    func reversed() -> CGPath {
        return NSBezierPath(cgPath: self).reversed.cgPath
    }
}
#endif

extension CGPath {
    
    static func build(_ initializer: (CGMutablePath) -> CGMutablePath) -> CGPath {
        return initializer(CGMutablePath())
    }
    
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
    
    func projected(z0: CGFloat, yaw: CGFloat, pitch: CGFloat, roll: CGFloat, eZ: CGFloat) -> CGPath {
        
        func embed3D(_ point: CGPoint, z0: CGFloat) -> CGPoint3D {
            return .init(x: point.x, y: point.y, z: z0)
        }
        
        func rotateCamera(_ point: CGPoint3D, yaw: CGFloat, pitch: CGFloat, roll: CGFloat) -> CGPoint3D {
            // Convert angles to radians
            let yawRad = yaw * .pi / 180
            let pitchRad = pitch * .pi / 180
            let rollRad = roll * .pi / 180
            
            // Rotation around the Y-axis (yaw)
            let x1 = point.x * cos(yawRad) - point.z * sin(yawRad)
            let z1 = point.x * sin(yawRad) + point.z * cos(yawRad)
            
            // Rotation around the X-axis (pitch)
            let y1 = point.y * cos(pitchRad) - z1 * sin(pitchRad)
            let z2 = point.y * sin(pitchRad) + z1 * cos(pitchRad)
            
            // Rotation around the Z-axis (roll)
            let x2 = x1 * cos(rollRad) - y1 * sin(rollRad)
            let y2 = x1 * sin(rollRad) + y1 * cos(rollRad)
            
            return .init(x: x2, y: y2, z: z2)
        }
        
        func project2D(_ point: CGPoint3D, eZ: CGFloat) -> CGPoint {
            return .init(x: eZ * point.x / point.z, y: eZ * point.y / point.z)
        }
        
        let map: Map2D = {
            project2D(rotateCamera(embed3D($0, z0: z0), yaw: yaw, pitch: pitch, roll: roll), eZ: eZ)
        }
        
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
}

// MARK: - Flattened

// Quadratic Bézier curve
struct QuadBezier {
    var p0: CGPoint
    var p1: CGPoint
    var p2: CGPoint
}

// Cubic Bézier curve
struct CubicBezier {
    var p0: CGPoint
    var p1: CGPoint
    var p2: CGPoint
    var p3: CGPoint
}

extension CGPath {
    // Flattens the path into a new CGPath with only line segments
    func flattened(tolerance: CGFloat) -> CGPath {
        let resultPath = CGMutablePath()
        var currentPoint = CGPoint.zero
        var hasMoved = false
        
        // Apply closure to process each path element
        applyWithBlock { element in
            switch element.pointee.type {
            case .moveToPoint:
                currentPoint = element.pointee.points[0]
                resultPath.move(to: currentPoint)
                hasMoved = true
                
            case .addLineToPoint:
                let nextPoint = element.pointee.points[0]
                resultPath.addLine(to: nextPoint)
                currentPoint = nextPoint
                
            case .addQuadCurveToPoint:
                let q = QuadBezier(
                    p0: currentPoint,
                    p1: element.pointee.points[0],
                    p2: element.pointee.points[1]
                )
                let flatPoints = flattenQuadBezier(q, tolerance: tolerance)
                for point in flatPoints.dropFirst() {
                    resultPath.addLine(to: point)
                }
                currentPoint = flatPoints.last ?? currentPoint
                
            case .addCurveToPoint:
                let c = CubicBezier(
                    p0: currentPoint,
                    p1: element.pointee.points[0],
                    p2: element.pointee.points[1],
                    p3: element.pointee.points[2]
                )
                let flatPoints = flattenCubicBezier(c, tolerance: tolerance)
                for point in flatPoints.dropFirst() {
                    resultPath.addLine(to: point)
                }
                currentPoint = flatPoints.last ?? currentPoint
                
            case .closeSubpath:
                if hasMoved {
                    resultPath.closeSubpath()
                }
            @unknown default:
                print("Unknown path element.")
            }
        }
        
        return resultPath
    }
}

// MARK: - Quadratic Bézier Flattening (Based on Raph Levien's Method)

func approxIntegral(_ x: CGFloat) -> CGFloat {
    let d: CGFloat = 0.67
    return x / (1 - d + pow(pow(d, 4) + 0.25 * x * x, 0.25))
}

func approxInvIntegral(_ x: CGFloat) -> CGFloat {
    let b: CGFloat = 0.39
    return x * (1 - b + sqrt(b * b + 0.25 * x * x))
}

func evalQuadBez(_ q: QuadBezier, t: CGFloat) -> CGPoint {
    let mt = 1 - t
    let x = q.p0.x * mt * mt + 2 * q.p1.x * t * mt + q.p2.x * t * t
    let y = q.p0.y * mt * mt + 2 * q.p1.y * t * mt + q.p2.y * t * t
    return .init(x: x, y: y)
}

struct QuadBezParams {
    let x0: CGFloat
    let x2: CGFloat
    let scale: CGFloat
    let cross: CGFloat
}

func quadBezMapToBasic(_ q: QuadBezier) -> QuadBezParams {
    let ddx = 2 * q.p1.x - q.p0.x - q.p2.x
    let ddy = 2 * q.p1.y - q.p0.y - q.p2.y
    let u0 = (q.p1.x - q.p0.x) * ddx + (q.p1.y - q.p0.y) * ddy
    let u2 = (q.p2.x - q.p1.x) * ddx + (q.p2.y - q.p1.y) * ddy
    let cross = (q.p2.x - q.p0.x) * ddy - (q.p2.y - q.p0.y) * ddx
    let x0 = cross != 0 ? u0 / cross : 0
    let x2 = cross != 0 ? u2 / cross : 0
    let scale = cross != 0 ? abs(cross) / (hypot(ddx, ddy) * abs(x2 - x0)) : 0
    return QuadBezParams(x0: x0, x2: x2, scale: scale, cross: cross)
}

func flattenQuadBezier(_ q: QuadBezier, tolerance: CGFloat) -> [CGPoint] {
    let params = quadBezMapToBasic(q)
    let a0 = approxIntegral(params.x0)
    let a2 = approxIntegral(params.x2)
    let count = 0.5 * abs(a2 - a0) * sqrt(params.scale / tolerance)
    let n = ceil(count)
    
    // Handle degenerate cases
    if !n.isFinite || n <= 1 {
        let divx = q.p0.x + q.p2.x - 2 * q.p1.x
        let divy = q.p0.y + q.p2.y - 2 * q.p1.y
        let tx = divx != 0 ? (q.p0.x - q.p1.x) / divx : CGFloat.infinity
        let ty = divy != 0 ? (q.p0.y - q.p1.y) / divy : CGFloat.infinity
        
        var ts: [CGFloat] = [0.0]
        if tx.isFinite && tx > 0 && tx < 1 {
            ts.append(tx)
        }
        if ty.isFinite && ty > 0 && ty < 1 && (ts.last ?? 0) < ty {
            ts.append(ty)
        }
        ts.append(1.0)
        return ts.map { evalQuadBez(q, t: $0) }
    }
    
    let u0 = approxInvIntegral(a0)
    let u2 = approxInvIntegral(a2)
    var ts: [CGFloat] = [0]
    for i in 1..<Int(n) {
        let u = approxInvIntegral(a0 + ((a2 - a0) * CGFloat(i)) / CGFloat(n))
        let t = (u - u0) / (u2 - u0)
        ts.append(t)
    }
    ts.append(1)
    return ts.map { evalQuadBez(q, t: $0) }
}

// MARK: - Cubic Bézier Flattening

func evalCubicBez(_ c: CubicBezier, t: CGFloat) -> CGPoint {
    let t2 = t * t
    let t3 = t2 * t
    let mt = 1 - t
    let mt2 = mt * mt
    let mt3 = mt2 * mt
    let x = c.p0.x * mt3 + c.p1.x * 3 * mt2 * t + c.p2.x * 3 * mt * t2 + c.p3.x * t3
    let y = c.p0.y * mt3 + c.p1.y * 3 * mt2 * t + c.p2.y * 3 * mt * t2 + c.p3.y * t3
    return .init(x: x, y: y)
}

func lerp(_ v0: CGFloat, _ v1: CGFloat, t: CGFloat) -> CGFloat {
    return (1 - t) * v0 + t * v1
}

func lineAt(_ p0: CGPoint, _ p1: CGPoint, t: CGFloat) -> CGPoint {
    return .init(x: lerp(p0.x, p1.x, t: t), y: lerp(p0.y, p1.y, t: t))
}

func cubicBezSplitRange(_ c: CubicBezier, t0: CGFloat, t1: CGFloat) -> CubicBezier {
    let from = evalCubicBez(c, t: t0)
    let to = evalCubicBez(c, t: t1)
    let dt = t1 - t0
    let d = QuadBezier(
        p0: .init(x: c.p1.x - c.p0.x, y: c.p1.y - c.p0.y),
        p1: .init(x: c.p2.x - c.p1.x, y: c.p2.y - c.p1.y),
        p2: .init(x: c.p3.x - c.p2.x, y: c.p3.y - c.p2.y)
    )
    let ctrl1 = evalQuadBez(d, t: t0)
    let ctrl2 = evalQuadBez(d, t: t1)
    return CubicBezier(
        p0: from,
        p1: .init(x: from.x + ctrl1.x * dt, y: from.y + ctrl1.y * dt),
        p2: .init(x: to.x - ctrl2.x * dt, y: to.y - ctrl2.y * dt),
        p3: to
    )
}

func cubicBezToQuadratic(_ c: CubicBezier) -> QuadBezier {
    let c1x = (c.p1.x * 3 - c.p0.x) * 0.5
    let c1y = (c.p1.y * 3 - c.p0.y) * 0.5
    let c2x = (c.p2.x * 3 - c.p3.x) * 0.5
    let c2y = (c.p2.y * 3 - c.p3.y) * 0.5
    let cx = (c1x + c2x) * 0.5
    let cy = (c1y + c2y) * 0.5
    return QuadBezier(p0: c.p0, p1: .init(x: cx, y: cy), p2: c.p3)
}

func cubicBezNumQuadratics(_ c: CubicBezier, tolerance: CGFloat) -> Int {
    let x = c.p0.x - 3 * c.p1.x + 3 * c.p2.x - c.p3.x
    let y = c.p0.y - 3 * c.p1.y + 3 * c.p2.y - c.p3.y
    let err = x * x + y * y
    let result = err / (432.0 * tolerance * tolerance)
    return max(Int(ceil(pow(result, 1.0 / 6.0))), 1)
}

func flattenCubicBezier(_ c: CubicBezier, tolerance: CGFloat) -> [CGPoint] {
    let numQuads = cubicBezNumQuadratics(c, tolerance: tolerance)
    let step = 1.0 / CGFloat(numQuads)
    var t0: CGFloat = 0.0
    var quads: [QuadBezier] = []
    
    for _ in 0..<numQuads - 1 {
        let t1 = t0 + step
        let quad = cubicBezSplitRange(c, t0: t0, t1: t1)
        quads.append(cubicBezToQuadratic(quad))
        t0 = t1
    }
    
    let quad = cubicBezSplitRange(c, t0: t0, t1: 1.0)
    quads.append(cubicBezToQuadratic(quad))
    
    return quads.flatMap { flattenQuadBezier($0, tolerance: tolerance) }.removingDuplicates()
}

// MARK: - Helper Extension

extension Array where Element == CGPoint {
    func removingDuplicates() -> [CGPoint] {
        guard !isEmpty else { return [] }
        var result = [self[0]]
        for i in 1..<count {
            if self[i].x != result.last!.x || self[i].y != result.last!.y {
                result.append(self[i])
            }
        }
        return result
    }
}
