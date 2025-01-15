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
