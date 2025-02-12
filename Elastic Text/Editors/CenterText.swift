//
//  CenterText.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/16/25.
//

import CoreGraphics
import CoreText

class CenterText: Editor {
    
    private static let fonts: [String] = [
        "SF Pro",
        "OrbitMaxenceDuterne-Regular",
        "SpaceGrotesk-Medium",
        "Sporting Grotesque"
    ]
    
    let name: String = "Center Text"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "Hello, world.", defaultValue: "Hello, world."),
            .indexed(name: "Font", value: 0, valueStrings: CenterText.fonts, defaultValue: 0),
            .float(name: "Size", value: 800, range: 0...4000, defaultValue: 800),
            .float(name: "x Offset", value: 0, range: -4000...4000, defaultValue: 0),
            .float(name: "y Offset", value: 0, range: -4000...4000, defaultValue: 0),
            .float(name: "Rotation", value: 0, range: -360...360, defaultValue: 0),
            .float(name: "Shear X", value: 0, range: -2...2, defaultValue: 0),
        ])
    ])
    
    init() {
        FontLoader.registerFont(named: "OrbitMaxenceDuterne-Regular", ext: "ttf")
        FontLoader.registerFont(named: "SpaceGrotesk-Medium", ext: "ttf")
        FontLoader.registerFont(named: "SportingGrotesque-Regular", ext: "otf")
    }
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        //
        context.background(.white, size: size)
        
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        
        let text = params.main?.text?.asString() ?? ""
        let xOff = params.main?.xOffset?.asFloat() ?? 0
        let yOff = params.main?.yOffset?.asFloat() ?? 0
        let rotation = params.main?.rotation?.asFloat() ?? 0
        let shear = params.main?.shearX?.asFloat() ?? 0

        let tX = center.x + xOff
        let tY = center.y + yOff
        
        let transform: CGAffineTransform =
            .identity
            .shearX(-shear)
            .translatedBy(x: tX + shear * tY, y: tY) // Realign transformed x value.
//            .shearY(-shear)
//            .translatedBy(x: tX, y: tY + shear * tX) // Realign transformed y value.
            .rotated(by: CGFloat.pi * -rotation / 180)
        
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont)
        context.run(with: transform) {
//            let blue: CGColor = .init(red: 0, green: 0, blue: 1, alpha: 0.1)
//            $0.setFillColor(blue)
//            $0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
            
            $0.setFillColor(.black)
            $0.setStrokeColor(.black)
            $0.setLineWidth(1)
            setter.draw(in: $0, textMode: .center)
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        //
        let index = params.main?.font?.asIndex() ?? 0
        let fontName = Self.fonts[index]
        
        let fontSize = params.main?.size?.asFloat() ?? 0
        return CTFontCreateWithName(fontName as CFString, fontSize, nil)
    }
}
