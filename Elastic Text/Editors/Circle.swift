//
//  Circle.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/11/25.
//

import CoreGraphics
import CoreText

class Circle: Editor {
    
    let name: String = "Circle"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "Hello, world.", defaultValue: "Hello, world."),
            .float(name: "Size", value: 800, range: 0...1000, defaultValue: 800),
            .float(name: "Rotation", value: 12.5, range: -50...50, defaultValue: 12.5),
            .float(name: "x Offset", value: 0, range: -2000...2000, defaultValue: 0),
            .float(name: "y Offset", value: 0, range: -2000...2000, defaultValue: 0),
            .color(name: "Text Color", value: .black, defaultValue: .black),
            .color(name: "BG Color", value: .white, defaultValue: .white),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        //
        let bgColor = params.main?.bgColor?.asColor() ?? .white
        let textColor = params.main?.textColor?.asColor() ?? .black
        
        context.background(bgColor, size: size)
        
        
        let text = params.main?.text?.asString() ?? ""
        let sz = params.main?.size?.asFloat() ?? 100
        
        // Create a CTFont from the UIFont
        let ctFont = CTFontCreateWithName("SF Pro" as CFString, sz, nil)
        
        context.translateBy(x: 0, y: size.height) // Move the origin to the top-left corner
        context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
        
        // Save the current graphics state
        context.saveGState()
        
        let xOff = params.main?.xOffset?.asFloat() ?? 0
        let yOff = params.main?.yOffset?.asFloat() ?? 0
        let rot = params.main?.rotation?.asFloat() ?? 100
        let pos: CGPoint = .init(x: xOff, y: yOff)
        let tx: CGAffineTransform = .init(rotationAngle: (rot * t / 360) * 2 * .pi)
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont)
        
        context.setFillColor(textColor)
        for angle in [CGFloat.zero, .pi / 2, .pi, .pi * 3 / 2] {
            context.textMatrix = tx.rotated(by: angle)
            context.textPosition = pos
            setter.draw(in: context)
        }
        
        // Restore the graphics state
        context.restoreGState()
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.asFloat() ?? 0
        return CTFontCreateWithName("SF Pro" as CFString, fontSize, nil)
    }
}
