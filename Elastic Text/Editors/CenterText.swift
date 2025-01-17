//
//  CenterText.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/16/25.
//

import AppKit
import CoreGraphics

class CenterText: Editor {
    
    let name: String = "Center Text"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .init(name: "Text", value: "Hello, world.", default: "Hello, world."),
            .init(name: "Size", value: 800, range: 0...2000, default: 800),
            .init(name: "x Offset", value: 0, range: -2000...2000, default: 0),
            .init(name: "y Offset", value: 0, range: -2000...2000, default: 0),
            .init(name: "Rotation", value: 0, range: -360...360, default: 0),
            .init(name: "Shear X", value: 0, range: -2...2, default: 0),
            .init(name: "Mode", value: 0, range: 0...1, default: 0)
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        //
        context.background(.white, size: size)
        
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        
        let text = params.main?.text?.value.get() as? String ?? ""
        let fontSize = params.main?.size?.value.get() as? CGFloat ?? 0
        let xOff = params.main?.xOffset?.value.get() as? CGFloat ?? 0
        let yOff = params.main?.yOffset?.value.get() as? CGFloat ?? 0
        let rotation = params.main?.rotation?.value.get() as? CGFloat ?? 0
        let shear = params.main?.shearX?.value.get() as? CGFloat ?? 0
        let modeCorner = (params.main?.mode?.value.get() as? CGFloat ?? 0) > 0.5

        // Create a CTFont from the UIFont
        let ctFont = CTFontCreateWithName("SF Pro" as CFString, fontSize, nil)
        
        let tX = center.x + xOff
        let tY = center.y + yOff
        
        let transform: CGAffineTransform =
            .identity
            .shearX(-shear)
            .translatedBy(x: tX + shear * tY, y: tY) // Realign transformed x value.
//            .shearY(-shear)
//            .translatedBy(x: tX, y: tY + shear * tX) // Realign transformed y value.
            .rotated(by: CGFloat.pi * -rotation / 180)
        
        let setter: TextSetter = .init(text: text, fontProvider: { _, _ in ctFont })
        context.run(with: transform) {
            $0.setFillColor(NSColor.blue.withAlphaComponent(0.1).cgColor)
            $0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: modeCorner ? .corner : .center)
            setter.draw(in: $0, textMode: modeCorner ? .left : .center)
        }
    }
}
