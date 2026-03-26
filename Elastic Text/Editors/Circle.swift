//
//  Circle.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/11/25.
//

import CoreGraphics
import CoreText

class Circle: Editor {
    
    private static let fonts: [String] = [
        "SF Pro",
        "OrbitMaxenceDuterne-Regular",
        "SpaceGrotesk-Medium",
        "Sporting Grotesque"
    ]
    
    let name: String = "Circle"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "Hello, world.", defaultValue: "Hello, world."),
            .indexed(name: "Font", value: 0, valueStrings: Circle.fonts, defaultValue: 0),
            .float(name: "Size", value: 100, range: 100...1000, defaultValue: 100),
            .float(name: "x Offset", value: 0, range: -1000...1000, defaultValue: 0),
            .float(name: "y Offset", value: 0, range: -1000...1000, defaultValue: 0),
            .float(name: "Radius", value: 400, range: 100...1000, defaultValue: 400),
            .float(name: "Rotation", value: 0, range: -3.14159...3.14159, defaultValue: 0),
            .float(name: "Theta 0", value: -3.14159, range: -3.14159...3.14159, defaultValue: -3.14159),
            .float(name: "Theta 1", value: 3.14159, range: -3.14159...3.14159, defaultValue: 3.14159),
            .float(name: "Tracking", value: 0, range: -25...25, defaultValue: 0),
            .color(name: "Text Color", value: .black, defaultValue: .black),
            .color(name: "BG Color", value: .white, defaultValue: .white),
            .boolean(name: "Debug", value: false, defaultValue: false)
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        //
        let bgColor = params.main?.bgColor?.asColor() ?? .white
        let textColor = params.main?.textColor?.asColor() ?? .black
        
        context.background(bgColor, size: size)

        let r = params.main?.radius?.asFloat() ?? 100
        let rotation = params.main?.rotation?.asFloat() ?? 0
        let xOff = params.main?.xOffset?.asFloat() ?? 0
        let yOff = params.main?.yOffset?.asFloat() ?? 0
        let start = params.main?.theta0?.asFloat() ?? 0
        let end = params.main?.theta1?.asFloat() ?? 1
        let tracking = params.main?.tracking?.asFloat() ?? 0
        let debug = params.main?.debug?.asBool() ?? false
        
        let text = params.main?.text?.asString() ?? "Hello"
        
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, multiline: false, tracking: tracking)
        
        for i in 0..<5 {
            let radius = r + (setter.size.height * CGFloat(i))
            
            let ellipse: CGPath = .build { path in
                let offset: CGPoint = .init(x: xOff, y: yOff)
                path.addArc(center: .zero + offset, radius: radius, startAngle: min(start, end), endAngle: max(start, end), clockwise: false)
                return path
            }.flattened(threshold: 1)
            
            let tx: CGAffineTransform = .identity
                .translatedBy(x: size.width / 2, y: size.height / 2)
                .rotated(by: rotation - 2 * CGFloat.pi * sin(sin(CGFloat(i + 1)) * t))
            
            context.run(with: tx) {
                if debug {
                    $0.setStrokeColor(.black)
                    $0.addPath(ellipse)
                    $0.strokePath()
                }
                $0.setStrokeColor(textColor)
                $0.setFillColor(textColor)
                setter.draw(in: $0, along: ellipse, debug: debug)
            }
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
