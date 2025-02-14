//
//  CGAffineTransform+Extras.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/15/25.
//

import CoreGraphics

extension CGAffineTransform {
    /// Creates a horizontal shear transform.
    init(shearX sx: CGFloat) {
        self.init(1, 0, sx, 1, 0, 0)
    }
    
    /// Creates a vertical shear transform.
    init(shearY sy: CGFloat) {
        self.init(1, sy, 0, 1, 0, 0)
    }
    
    /// Shear horizontally by `factor` and then translate along x-axis so that `yPos` appears fixed.
    func shearedHorizontally(by factor: CGFloat, about yPos: CGFloat = 0) -> CGAffineTransform {
        self.concatenating(.init(shearX: factor))
            .translatedBy(x: -factor * yPos, y: 0)
    }
    
    /// Shear vertically by `factor` and then translate along y-axis so that `xPos` appears fixed.
    func shearedVertically(by factor: CGFloat, about xPos: CGFloat = 0) -> CGAffineTransform {
        self.concatenating(.init(shearY: factor))
            .translatedBy(x: 0, y: -factor * xPos)
    }
    
    /// Translate to `xPos` and scale x-axis by -1.
    func flippedHorizontally(from xPos: CGFloat) -> CGAffineTransform {
        self.translatedBy(x: xPos, y: 0)
            .scaledBy(x: -1, y: 1)
    }
    
    /// Translate to `yPos` and scale y-axis by -1.
    func flippedVertically(from yPos: CGFloat) -> CGAffineTransform {
        self.translatedBy(x: 0, y: yPos)
            .scaledBy(x: 1, y: -1)
    }
    
    /// Translate to a point, rotate, and translate back.
    func rotated(by angle: CGFloat, about point: CGPoint) -> CGAffineTransform {
        self.translatedBy(x: point.x, y: point.y)
            .rotated(by: angle)
            .translatedBy(x: -point.x, y: -point.y)
    }
}
