//
//  XYZ.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/14/25.
//

import AppKit
import CoreGraphics
import CoreText

class XYZ: Editor {
    
    let name: String = "XYZ"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .init(name: "Text", value: "Hello, world.", default: "Hello, world."),
            .init(name: "Size", value: 800, range: 0...1000, default: 800),
            .init(name: "x Offset", value: 0, range: -2000...2000, default: 0),
            .init(name: "y Offset", value: 0, range: -2000...2000, default: 0),
            .init(name: "X", value: 0, range: -3.14159...3.14159, default: 0),
            .init(name: "Y", value: 0, range: -3.14159...3.14159, default: 0),
            .init(name: "Z", value: 0, range: -3.14159...3.14159, default: 0),
            .init(name: "Text Color", value: NSColor.black, default: NSColor.black),
            .init(name: "BG Color", value: NSColor.white, default: NSColor.white),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        let bgColor = params.main?.bgColor?.value.get() as? NSColor ?? .white
        //let textColor = params.main?.textColor?.value.get() as? NSColor ?? .black

        context.background(bgColor.cgColor, size: size)
        
        let text = params.main?.text?.value.get() as? String ?? ""
        let sz = params.main?.size?.value.get() as? CGFloat ?? 100
        
        // Create a CTFont from the UIFont
        let ctFont = CTFontCreateWithName("SF Pro" as CFString, sz, nil)
        
        context.translateBy(x: 0, y: size.height) // Move the origin to the top-left corner
        context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
        
        // Save the current graphics state
        context.saveGState()
        
        let xOff = params.main?.xOffset?.value.get() as? CGFloat ?? 0
        let yOff = params.main?.yOffset?.value.get() as? CGFloat ?? 0
        let pos: CGPoint = .init(x: xOff, y: yOff)
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont)
        
        let x = params.main?.x?.value.get() as? CGFloat ?? 0
        let y = params.main?.y?.value.get() as? CGFloat ?? 0
        let z = params.main?.z?.value.get() as? CGFloat ?? 0
        context.translateBy(x: pos.x, y: pos.y)
        setter.drawRot(in: context, x: x, y: y, z: z)
        
        // Restore the graphics state
        context.restoreGState()
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.value.get() as? CGFloat ?? 0
        return CTFontCreateWithName("SF Pro" as CFString, fontSize, nil)
    }
}
