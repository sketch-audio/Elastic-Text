//
//  Replicate.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/27/25.
//

import Cocoa

class Replicate: Editor {
    
    let name: String = "Replicate"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .init(name: "Text", value: "HO\\nDU", default: "HO\\nDU"),
            .init(name: "Size", value: 500, range: 100...2000, default: 500),
            .init(name: "Rate", value: 2, range: 0.5...10, default: 2),
            .init(name: "Amount X", value: 0, range: 0...0.5, default: 0),
            .init(name: "Amount Y", value: 0, range: 0...0.5, default: 0),
            .init(name: "Warp X", value: 0, range: -1...1, default: 0),
            .init(name: "Warp Y", value: 0, range: -1...1, default: 0),
            .init(name: "Leading", value: 0, range: -0.5...0.5, default: 0),
            
            .init(name: "BG Color", value: NSColor.white, default: NSColor.white),
            .init(name: "Text Color 1", value: NSColor.black, default: NSColor.black),
            .init(name: "Text Color 2", value: NSColor.black, default: NSColor.black),
            .init(name: "Text Color 3", value: NSColor.black, default: NSColor.black),
            .init(name: "Text Color 4", value: NSColor.black, default: NSColor.black),
            .init(name: "Text Color 5", value: NSColor.black, default: NSColor.black),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        let bgColor = params.main?.bgColor?.value.get() as? NSColor ?? .white
        context.background(bgColor.cgColor, size: size)
        
        let text = params.main?.text?.value.get() as? String ?? ""
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        let rate = params.main?.rate?.value.get() as? CGFloat ?? 0.5
        
        
        var tx: CGFloat = .zero
        var ty: CGFloat = .zero
        
        let leading = params.main?.leading?.value.get() as? CGFloat ?? 0
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, leading: leading)
        
        let textColor1 = params.main?.textColor1?.value.get() as? NSColor ?? .black
        let textColor2 = params.main?.textColor2?.value.get() as? NSColor ?? .black
        let textColor3 = params.main?.textColor3?.value.get() as? NSColor ?? .black
        let textColor4 = params.main?.textColor4?.value.get() as? NSColor ?? .black
        let textColor5 = params.main?.textColor5?.value.get() as? NSColor ?? .black

        let colors = [textColor1, textColor2, textColor3, textColor4, textColor5]
        
        if setter.size.width == 0 || setter.size.height == 0 { return }
        
        while tx < size.width {
    
            while ty < size.height {
                
                let transform: CGAffineTransform =
                    .identity
                    .translatedBy(x: tx, y: ty)
                
                context.run(with: transform) {
                    //$0.setFillColor(NSColor.blue.withAlphaComponent(0.1).cgColor)
                    //$0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
                    let r = choose(t: rate * t, p: 2 * .pi * (tx / size.width - ty / size.height))
                    let color = colors[Int((4 * r).rounded())]
                    
                    //let textColor = params.main?.textColor?.value.get() as? NSColor ?? .black
                    context.setFillColor(color.cgColor)
                    setter.draw(in: $0, textMode: .left, with: nil)
                }
                
                ty += setter.size.height
            }
            
            tx += setter.size.width
            ty = .zero
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.value.get() as? CGFloat ?? 0
        return CTFontCreateWithName("SF Pro Black" as CFString, fontSize, nil)
    }
    
    private func choose(t: CGFloat, p: CGFloat) -> CGFloat {
//        let y = sin(4.9 * t + p) + pow(sin(11.1 * t + p), 3) + pow(sin(8.3 * t + p), 5)
//        return (y + 3) / 6
        return max(sin(t + p), 0)
    }
}
