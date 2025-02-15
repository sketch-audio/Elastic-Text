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
