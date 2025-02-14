//
//  Replicate.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/27/25.
//

import CoreGraphics
import CoreText

class Replicate: Editor {
    
    let name: String = "Replicate"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "HO\\nDU", defaultValue: "HO\\nDU"),
            .float(name: "Size", value: 500, range: 100...2000, defaultValue: 500),
            .float(name: "Rate", value: 2, range: 0.5...10, defaultValue: 2),
            .float(name: "Amount X", value: 0, range: 0...0.5, defaultValue: 0),
            .float(name: "Amount Y", value: 0, range: 0...0.5, defaultValue: 0),
            .float(name: "Warp X", value: 0, range: -1...1, defaultValue: 0),
            .float(name: "Warp Y", value: 0, range: -1...1, defaultValue: 0),
            .float(name: "Leading", value: 0, range: -0.5...0.5, defaultValue: 0),
            
            .color(name: "BG Color", value: .white, defaultValue: .white),
            .color(name: "Text Color 1", value: .black, defaultValue: .black),
            .color(name: "Text Color 2", value: .black, defaultValue: .black),
            .color(name: "Text Color 3", value: .black, defaultValue: .black),
            .color(name: "Text Color 4", value: .black, defaultValue: .black),
            .color(name: "Text Color 5", value: .black, defaultValue: .black),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        let bgColor = params.main?.bgColor?.asColor() ?? .white
        context.background(bgColor, size: size)
        
        let text = params.main?.text?.asString() ?? ""
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        let rate = params.main?.rate?.asFloat() ?? 0.5
        
        
        var tx: CGFloat = .zero
        var ty: CGFloat = .zero
        
        let leading = params.main?.leading?.asFloat() ?? 0
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, leading: leading)
        
        let textColor1 = params.main?.textColor1?.asColor() ?? .black
        let textColor2 = params.main?.textColor2?.asColor() ?? .black
        let textColor3 = params.main?.textColor3?.asColor() ?? .black
        let textColor4 = params.main?.textColor4?.asColor() ?? .black
        let textColor5 = params.main?.textColor5?.asColor() ?? .black

        let colors = [textColor1, textColor2, textColor3, textColor4, textColor5]
        
        if setter.size.width == 0 || setter.size.height == 0 { return }
        
        while tx < size.width {
    
            while ty < size.height {
                
                let transform: CGAffineTransform =
                    .identity
                    .translatedBy(x: tx, y: ty)
                
                context.run(with: transform) {
                    //$0.setFillColor(.blue.withAlphaComponent(0.1).cgColor)
                    //$0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
                    let r = choose(t: rate * t, p: 2 * .pi * (tx / size.width - ty / size.height))
                    let color = colors[Int((4 * r).rounded())]
                    
                    //let textColor = params.main?.textColor?.value.get() as?  ?? .black
                    context.setFillColor(color)
                    setter.draw(in: $0, rectMode: .corner, with: nil)
                }
                
                ty += setter.size.height
            }
            
            tx += setter.size.width
            ty = .zero
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.asFloat() ?? 0
        return CTFontCreateWithName("SF Pro Black" as CFString, fontSize, nil)
    }
    
    private func choose(t: CGFloat, p: CGFloat) -> CGFloat {
//        let y = sin(4.9 * t + p) + pow(sin(11.1 * t + p), 3) + pow(sin(8.3 * t + p), 5)
//        return (y + 3) / 6
        return max(sin(t + p), 0)
    }
}
