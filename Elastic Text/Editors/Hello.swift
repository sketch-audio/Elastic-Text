//
//  Hello.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import Cocoa

class Hello: Editor {
    
    let name: String = "Hello"
    
    let allParameters: AllParameters = .init(groups: [
        .init(name: "Rectangle", parameters: [
            .init(name: "Text", value: "Hello, world.", default: "Hello, world."),
            .init(name: "Size", value: 100, range: 0...500, default: 100),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat, scale: CGFloat) {
        //
        context.scaleBy(x: scale, y: scale)
        let width = size.width / scale
        let height = size.height / scale
        
        let bg: CGRect = .init(x: 0, y: 0, width: width, height: height)
        context.setFillColor(.white)
        context.fill([bg])
        
        func rect(size: CGFloat, color: NSColor) {
            context.translateBy(x: width / 2, y: height / 2)
            let r: CGFloat = size
            let rect: CGRect = .init(x: -r, y: -r, width: 2 * r, height: 2 * r)
            var tx: CGAffineTransform = .init(rotationAngle: sin(t))
            
            context.setFillColor(color.cgColor)
            context.addPath(.init(rect: rect, transform: &tx))
            context.fillPath()
            context.translateBy(x: -width / 2, y: -height / 2)
        }
        
        let size = allParameters.rectangle?.size?.value.get() as? CGFloat ?? 100
        rect(size: size, color: .black)
        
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
        
        context.translateBy(x: width / 2, y: height / 2)
        let rect: CGRect = .init(x: -textSize.width/2, y: -textSize.height/2, width: textSize.width, height: textSize.height)
        var tx: CGAffineTransform = .identity
        
        context.setFillColor(NSColor.blue.cgColor)
        context.addPath(.init(rect: rect, transform: &tx))
        context.fillPath()
        context.translateBy(x: -width / 2, y: -height / 2)
        
        // Save the current graphics state
        context.saveGState()
        
        context.translateBy(x: 0, y: height) // Move the origin to the top-left corner
        context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
        context.textPosition = .init(x: (width - textSize.width) / 2, y: (height - textSize.height) / 2 + descent)
        CTLineDraw(line, context)
        
        // Restore the graphics state
        context.restoreGState()
    }
}
