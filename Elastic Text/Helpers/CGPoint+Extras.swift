//
//  CGPoint+Extras.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/4/25.
//

import CoreGraphics

/// A two-dimensional map.
typealias Map2D = (CGPoint) -> CGPoint

/// A point in three-dimensional space.
struct CGPoint3D {
    var x: CGFloat
    var y: CGFloat
    var z: CGFloat
}

extension CGPoint {
    /// Initialize with polar coordinates.
    init(r: CGFloat, theta: CGFloat, relativeTo origin: CGPoint = .zero) {
        self.init(x: origin.x + r * cos(theta), y: origin.y - r * sin(theta))
    }
    
    /// Get the midpoint of two points.
    static func midpoint(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
        return .init(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }
    
    /// Get the distance to a point.
    func distance(to point: CGPoint) -> CGFloat {
        let dx = self.x - point.x
        let dy = self.y - point.y
        return sqrt(dx * dx + dy * dy)
    }
    
    /// Angle to positive x-axis.
    func angle(to point: CGPoint) -> CGFloat {
        let dx = point.x - self.x
        let dy = point.y - self.y
        return atan2(-dy, dx)
    }
    
    /// Scale a unit point to a point in `size`.
    func fromUnit(to size: CGSize) -> CGPoint {
        return .init(x: self.x * size.width, y: self.y * size.height)
    }
    
    /// Scale a point in `size` to a unit point.
    func toUnit(from size: CGSize) -> CGPoint {
        return .init(x: self.x / size.width, y: self.y / size.height)
    }
}
    
// MARK: - Addition & Subtraction

extension CGPoint {
    /// Add
    static func +(lhs: CGPoint, rhs: CGPoint) -> CGPoint {
        return CGPoint(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }
    
    /// Subtract
    static func -(lhs: CGPoint, rhs: CGPoint) -> CGPoint {
        return CGPoint(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }
    
    /// Add
    static func +=(lhs: inout CGPoint, rhs: CGPoint) {
        lhs = lhs + rhs
    }
    
    /// Subtract
    static func -=(lhs: inout CGPoint, rhs: CGPoint) {
        lhs = lhs - rhs
    }
}

extension CGPoint {
    static func *(lhs: CGPoint, rhs: CGFloat) -> CGPoint {
        return CGPoint(x: lhs.x * rhs, y: lhs.y * rhs)
    }
    
    static func *(lhs: CGFloat, rhs: CGPoint) -> CGPoint {
        return CGPoint(x: rhs.x * lhs, y: rhs.y * lhs)
    }
}
