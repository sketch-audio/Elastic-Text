//
//  Hello.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import Cocoa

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
}

class Hello: Editor {
    
    let name: String = "Hello"
    
    let allParameters: AllParameters = .init(groups: [
        .init(name: "Rectangle", parameters: [
            .init(name: "Text", value: "Hello, world.", default: "Hello, world."),
            .init(name: "Size", value: 100, range: 0...500, default: 100),
            .init(name: "Shear X", value: 0, range: -2...2, default: 0),
            .init(name: "Shear Y", value: 0, range: -2...2, default: 0),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        context.background(.white, size: size)
        
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        let r = allParameters.rectangle?.size?.value.get() as? CGFloat ?? 100
        
        let sx = allParameters.rectangle?.shearX?.value.get() as? CGFloat ?? 0
        let sy = allParameters.rectangle?.shearY?.value.get() as? CGFloat ?? 0

        context.setFillColor(NSColor.black.cgColor)
        
        let ctrX = center.x - sx * center.y
        let ctrY = center.y - sy * center.x
        
        let transform: CGAffineTransform =
            .identity
            //.translatedBy(x: center.x, y: center.y)
//            .shearX(sx)
//            .translatedBy(x: center.x - sx * center.y, y: 0)
            .shearY(sy)
            .translatedBy(x: center.x, y: center.y - sy * center.x)
            //.rotated(by: .pi / 6)
        
        context.run(with: transform) {
            $0.rect(x: 0, y: 0, w: 2 * r, h: 2 * r, mode: .center)
        }
        
        let string = allParameters.rectangle?.text?.value.get() as? String ?? ""
        // Create an NSAttributedString with the specified attributes
        let attributedString = NSAttributedString(
            string: string,
            attributes: [
                .foregroundColor: NSColor.red,
                .font: NSFont(name: "SF Pro", size: 100)!
            ]
        )
        
        // Create a CTLine from the attributed string
        let line = CTLineCreateWithAttributedString(attributedString)
        
        // Get typographic bounds
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        var leading: CGFloat = 0
        CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        
        let textSize = attributedString.size()
        
        context.translateBy(x: size.width / 2, y: size.height / 2)
        let rect: CGRect = .init(x: -textSize.width/2, y: -textSize.height/2, width: textSize.width, height: textSize.height)
        var tx: CGAffineTransform = .identity
        
        context.setFillColor(NSColor.blue.cgColor)
        context.addPath(.init(rect: rect, transform: &tx))
        context.fillPath()
        context.translateBy(x: -size.width / 2, y: -size.height / 2)
        
        // Save the current graphics state
        context.saveGState()
        
        context.translateBy(x: 0, y: size.height) // Move the origin to the top-left corner
        context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
        context.textPosition = .init(x: (size.width - textSize.width) / 2, y: (size.height - textSize.height) / 2 + descent)
        CTLineDraw(line, context)
        
        // Restore the graphics state
        context.restoreGState()
    }
}
