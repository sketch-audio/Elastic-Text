//
//  Squishy.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/24/25.
//

import CoreGraphics
import CoreText

class Squishy: Editor {
    
    let name: String = "Squishy"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "HO\\nDU", defaultValue: "HO\\nDU"),
            .float(name: "Size", value: 500, range: 0...2000, defaultValue: 500),
            .float(name: "Rate", value: 2, range: 0.5...10, defaultValue: 2),
            
            .float(name: "Amount X", value: 0, range: 0...0.5, defaultValue: 0),
            .float(name: "Amount Y", value: 0, range: 0...0.5, defaultValue: 0),
            .float(name: "Warp X", value: 0, range: -1...1, defaultValue: 0),
            .float(name: "Warp Y", value: 0, range: -1...1, defaultValue: 0),
            .float(name: "Leading", value: 0, range: -0.5...0.5, defaultValue: 0),
            .color(name: "Text Color", value: .black, defaultValue: .black),
            .color(name: "BG Color", value: .white, defaultValue: .white),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        let bgColor = params.main?.bgColor?.asColor() ?? .white
        context.background(bgColor, size: size)
        
        // Generate uniformly spaced points
        let spacingX: CGFloat = 100
        let spacingY: CGFloat = 100
        
        let nX = (size.width / spacingX) + 2
        let nY = (size.height / spacingY) + 2
        
        var points: [CGPoint] = []
        for i in 0..<Int(nX) {
            for j in 0..<Int(nY) {
                let x = CGFloat(i) * spacingX
                let y = CGFloat(j) * spacingY
                points.append(CGPoint(x: x, y: y))
            }
        }
        
        let rate = params.main?.rate?.asFloat() ?? 50
        
        let ampX = params.main?.amountX?.asFloat() ?? 0
        let ampY = params.main?.amountY?.asFloat() ?? 0

        let deltaX = cos(rate * t)*cos(rate * t)*cos(rate * t)//params.main?.warpX?.asFloat() ?? 0//
        let deltaY = sin(rate * t)*sin(rate * t)*sin(rate * t)//params.main?.warpY?.asFloat() ?? 0//
        
        let map: (CGPoint) -> CGPoint = { point in
            let dx = ampX * sin(.pi * point.x / size.width)
            let x = point.x + deltaX * dx
            
            let dy = ampY * sin(.pi * point.y / size.height)
            let y = point.y + deltaY * dy
            
            return CGPoint(x: floor(x), y: floor(y))
        }
        let transformed = points.map { map($0) }
        
        let red: CGColor = .init(red: 1, green: 0, blue: 0, alpha: 1)
        context.setStrokeColor(red)
        //drawGrid(context: context, points: transformed, rows: Int(nX), columns: Int(nY))
        
        let text = params.main?.text?.asString() ?? ""
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        let tX = center.x
        let tY = center.y
        
        let transform: CGAffineTransform =
            .identity
            .translatedBy(x: tX, y: tY)
        
        let leading = params.main?.leading?.asFloat() ?? 0
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, leading: leading)
        context.run(with: transform) {
//            let blue: CGColor = .init(red: 0, green: 0, blue: 1, alpha: 0.1)
//            $0.setFillColor(blue)
//            $0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
            
            let map2: (CGPoint) -> CGPoint = { point in
                let w = setter.size.width
                let h = setter.size.height
                let dx = w * ampX * sin(.pi * point.x / w)
                let x = point.x + deltaX * dx
                
                let dy = h * ampY * sin(.pi * point.y / h)
                let y = point.y + deltaY * dy
                
                return CGPoint(x: x, y: y)
            }
            
            let textColor = params.main?.textColor?.asColor() ?? .black
            context.setFillColor(textColor)
            context.setStrokeColor(textColor)
            setter.draw(in: $0, rectMode: .center, with: map2)
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.asFloat() ?? 0
        return CTFontCreateWithName("SF Pro Black" as CFString, fontSize, nil)
    }
    
    //
    func drawGrid(context: CGContext, points: [CGPoint], rows: Int, columns: Int) {
        guard rows > 1, columns > 1 else { return }

        // Set line color and width
        //context.setStrokeColor(.black)
        context.setLineWidth(1.0)
        
        // Draw horizontal lines
        for row in 0..<rows {
            let start = points[row * columns]
            let end = points[row * columns + (columns - 1)]
            context.move(to: start)
            context.addLine(to: end)
        }
        
        // Draw vertical lines
        for col in 0..<columns {
            let start = points[col]
            let end = points[(rows - 1) * columns + col]
            context.move(to: start)
            context.addLine(to: end)
        }
        
        // Stroke the paths
        context.strokePath()
    }
}
