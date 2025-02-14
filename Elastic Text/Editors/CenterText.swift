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
            .string(name: "Text", value: "ABC", defaultValue: "Hello, world."),
            .indexed(name: "Font", value: 0, valueStrings: CenterText.fonts, defaultValue: 0),
            .float(name: "Size", value: 800, range: 0...4000, defaultValue: 800),
            .float(name: "x Offset", value: 0, range: -4000...4000, defaultValue: 0),
            .float(name: "y Offset", value: 0, range: -4000...4000, defaultValue: 0),
            .float(name: "Rotation", value: 0, range: -360...360, defaultValue: 0),
            .float(name: "Shear X", value: 0, range: -2...2, defaultValue: 0),
            .float(name: "Tracking", value: 0, range: -10...10, defaultValue: 0),
            .float(name: "Leading", value: 0, range: -0.25...0.25, defaultValue: 0),
            .indexed(name: "Alignment", value: 0, valueStrings: TextAlignment.descriptions, defaultValue: 0),
            .boolean(name: "Debug", value: false, defaultValue: false)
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
        let shearX = params.main?.shearX?.asFloat() ?? 0
        let tracking = params.main?.tracking?.asFloat() ?? 0
        let leading = params.main?.leading?.asFloat() ?? 0
        let mode = params.main?.alignment?.asIndex() ?? 0
        let debug = params.main?.debug?.asBool() ?? false

        let tX = center.x + xOff
        let tY = center.y + yOff
        
        let transform: CGAffineTransform =
            .identity
            .shearedHorizontally(by: -shearX, about: tY)
            .translatedBy(x: tX, y: tY)
            .rotated(by: CGFloat.pi * -rotation / 180)
        
        let alignment: TextAlignment = .init(rawValue: mode) ?? .left
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, tracking: tracking, leading: leading, alignment: alignment)
        context.run(with: transform) {
            if debug {
                let blue: CGColor = .init(red: 0, green: 0, blue: 1, alpha: 0.1)
                $0.setFillColor(blue)
                $0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
            }
            
            $0.setFillColor(.black)
            $0.setStrokeColor(.black)
            $0.setLineWidth(1)
            setter.draw(in: $0, rectMode: .center, debug: debug)
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        //
        let index = params.main?.font?.asIndex() ?? 0
        let fontName = Self.fonts[index]
        
        let fontSize = params.main?.size?.asFloat() ?? 0
        //let s = CGFloat(position.char + 1)
        return CTFontCreateWithName(fontName as CFString, fontSize, nil)
    }
}
