//
//  Hello.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import Cocoa

class Hello: Editor {
    
    let name: String = "Hello"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .init(name: "Text", value: "Hello, world.", default: "Hello, world."),
            .init(name: "Size", value: 100, range: 0...500, default: 100),
            .init(name: "Shear Y", value: 0, range: -2...2, default: 0),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        context.background(.white, size: size)
//        
//        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
//        let r = params.main?.size?.value.get() as? CGFloat ?? 100
//        
//        let sy = params.main?.shearY?.value.get() as? CGFloat ?? 0
//
//        context.setFillColor(NSColor.black.cgColor)
//        
//        let transform: CGAffineTransform =
//            .identity
//            .shearY(sy)
//            .translatedBy(x: center.x, y: center.y - sy * center.x)
//        
//        context.run(with: transform) {
//            $0.rect(x: 0, y: 0, w: 2 * r, h: 2 * r, mode: .center)
//        }
//        
//        let string = params.main?.text?.value.get() as? String ?? ""
//        // Create an NSAttributedString with the specified attributes
//        let attributedString = NSAttributedString(
//            string: string,
//            attributes: [
//                .foregroundColor: NSColor.red,
//                .font: NSFont(name: "SF Pro", size: 100)!
//            ]
//        )
//        
//        // Create a CTLine from the attributed string
//        let line = CTLineCreateWithAttributedString(attributedString)
//        
//        // Get typographic bounds
//        var ascent: CGFloat = 0
//        var descent: CGFloat = 0
//        var leading: CGFloat = 0
//        CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
//        
//        let textSize = attributedString.size()
//        
//        context.translateBy(x: size.width / 2, y: size.height / 2)
//        let rect: CGRect = .init(x: -textSize.width/2, y: -textSize.height/2, width: textSize.width, height: textSize.height)
//        var tx: CGAffineTransform = .identity
//        
//        context.setFillColor(NSColor.blue.cgColor)
//        context.addPath(.init(rect: rect, transform: &tx))
//        context.fillPath()
//        context.translateBy(x: -size.width / 2, y: -size.height / 2)
//        
//        // Save the current graphics state
//        context.saveGState()
//        
//        context.translateBy(x: 0, y: size.height) // Move the origin to the top-left corner
//        context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
//        context.textPosition = .init(x: (size.width - textSize.width) / 2, y: (size.height - textSize.height) / 2 + descent)
//        CTLineDraw(line, context)
//        
//        // Restore the graphics state
//        context.restoreGState()
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        //let fontSize = params.main?.size?.value.get() as? CGFloat ?? 0
        return CTFontCreateWithName("SF Pro" as CFString, 24, nil)
    }
}
