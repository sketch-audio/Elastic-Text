//
//  XYZ.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/14/25.
//

import CoreGraphics
import CoreText

class XYZ: Editor {
    
    let name: String = "XYZ"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "Hello, world.", defaultValue: "Hello, world."),
            .float(name: "Size", value: 800, range: 0...1000, defaultValue: 800),
            .float(name: "x Offset", value: 0, range: -2000...2000, defaultValue: 0),
            .float(name: "y Offset", value: 0, range: -2000...2000, defaultValue: 0),
            .float(name: "X", value: 0, range: -3.14159...3.14159, defaultValue: 0),
            .float(name: "Y", value: 0, range: -3.14159...3.14159, defaultValue: 0),
            .float(name: "Z", value: 0, range: -3.14159...3.14159, defaultValue: 0),
            .color(name: "Text Color", value: .black, defaultValue: .black),
            .color(name: "BG Color", value: .white, defaultValue: .white),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        let bgColor = params.main?.bgColor?.asColor() ?? .white
        //let textColor = params.main?.textColor?.asColor()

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
        let pos: CGPoint = .init(x: xOff, y: yOff)
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont)
        
        let x = params.main?.x?.asFloat() ?? 0
        let y = params.main?.y?.asFloat() ?? 0
        let z = params.main?.z?.asFloat() ?? 0
        context.translateBy(x: pos.x, y: pos.y)
        //setter.drawRot(in: context, x: x, y: y, z: z)
        
        // Restore the graphics state
        context.restoreGState()
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.asFloat() ?? 0
        return CTFontCreateWithName("SF Pro" as CFString, fontSize, nil)
    }
}
