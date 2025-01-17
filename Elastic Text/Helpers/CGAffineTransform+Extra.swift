//
//  CGAffineTransform+Shear.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/15/25.
//

import CoreGraphics

extension CGAffineTransform {
    init(shearX sx: CGFloat) {
        self.init(1, 0, sx, 1, 0, 0)
    }
    
    init(shearY sy: CGFloat) {
        self.init(1, sy, 0, 1, 0, 0)
    }
    
    func shearX(_ sx: CGFloat) -> CGAffineTransform {
        self.concatenating(.init(shearX: sx))
    }
    
    func shearY(_ sy: CGFloat) -> CGAffineTransform {
        self.concatenating(.init(shearY: sy))
    }
    
    func flipX(width: CGFloat) -> CGAffineTransform {
        self.translatedBy(x: width, y: 0)
            .scaledBy(x: -1, y: 1)
    }
    
    func flipY(height: CGFloat) -> CGAffineTransform {
        self.translatedBy(x: 0, y: height)
            .scaledBy(x: 1, y: -1)
    }
}
