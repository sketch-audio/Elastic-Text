//
//  Circle.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/11/25.
//

import Cocoa

class Circle: Editor {
    
    let name: String = "Circle"
    
    let allParameters: AllParameters = .init(groups: [
        .init(name: "Rectangle", parameters: [
            .init(name: "Text", value: "Hello, world.", default: "Hello, world."),
            .init(name: "Size", value: 800, range: 0...1000, default: 800),
            .init(name: "Rotation", value: 12.5, range: -50...50, default: 12.5),
            .init(name: "x Offset", value: 0, range: -2000...2000, default: 0),
            .init(name: "y Offset", value: 0, range: -2000...2000, default: 0),
            .init(name: "Text Color", value: NSColor.black, default: NSColor.black),
            .init(name: "BG Color", value: NSColor.white, default: NSColor.white),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat, scale: CGFloat) {
        //
        context.scaleBy(x: scale, y: scale)
        let width = size.width / scale
        let height = size.height / scale
        
        let bgColor = allParameters.rectangle?.bgColor?.value.get() as? NSColor ?? .white
        let textColor = allParameters.rectangle?.textColor?.value.get() as? NSColor ?? .black

        let bg: CGRect = .init(x: 0, y: 0, width: width, height: height)
        context.setFillColor(bgColor.cgColor)
        context.fill([bg])
        
        let text = allParameters.rectangle?.text?.value.get() as? String ?? ""
        let size = allParameters.rectangle?.size?.value.get() as? CGFloat ?? 100
        
        // Create a CTFont from the UIFont
        let ctFont = CTFontCreateWithName("SF Pro" as CFString, size, nil)
        
        context.translateBy(x: 0, y: height) // Move the origin to the top-left corner
        context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
        
        // Save the current graphics state
        context.saveGState()
        
        let xOff = allParameters.rectangle?.xOffset?.value.get() as? CGFloat ?? 0
        let yOff = allParameters.rectangle?.yOffset?.value.get() as? CGFloat ?? 0
        let rot = allParameters.rectangle?.rotation?.value.get() as? CGFloat ?? 100
        let pos: CGPoint = .init(x: xOff, y: yOff)
        let tx: CGAffineTransform = .init(rotationAngle: (rot * t / 360) * 2 * .pi)
        let setter: TextSetter = .init(text: text, fontProvider: { _, _ in ctFont })
        
        context.setFillColor(textColor.cgColor)
        for angle in [CGFloat.zero, .pi / 2, .pi, .pi * 3 / 2] {
            context.textMatrix = tx.rotated(by: angle)
            context.textPosition = pos
            setter.draw(in: context)
        }
        
        // Restore the graphics state
        context.restoreGState()
    }
}
