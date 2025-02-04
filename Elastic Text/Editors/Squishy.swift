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
            .init(name: "Text", value: "HO\\nDU", default: "HO\\nDU"),
            .init(name: "Size", value: 500, range: 0...2000, default: 500),
            .init(name: "Rate", value: 2, range: 0.5...10, default: 2),
            
            .init(name: "Amount X", value: 0, range: 0...0.5, default: 0),
            .init(name: "Amount Y", value: 0, range: 0...0.5, default: 0),
            .init(name: "Warp X", value: 0, range: -1...1, default: 0),
            .init(name: "Warp Y", value: 0, range: -1...1, default: 0),
            .init(name: "Leading", value: 0, range: -0.5...0.5, default: 0),
            .init(name: "Text Color", value: .black, default: .black),
            .init(name: "BG Color", value: .white, default: .white),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        let bgColor = params.main?.bgColor?.value.get() as! CGColor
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
        
        let rate = params.main?.rate?.value.get() as? CGFloat ?? 50
        
        let ampX = params.main?.amountX?.value.get() as? CGFloat ?? 0
        let ampY = params.main?.amountY?.value.get() as? CGFloat ?? 0

        let deltaX = cos(rate * t)*cos(rate * t)*cos(rate * t)//params.main?.warpX?.value.get() as? CGFloat ?? 0//
        let deltaY = sin(rate * t)*sin(rate * t)*sin(rate * t)//params.main?.warpY?.value.get() as? CGFloat ?? 0//
        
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
        
        let text = params.main?.text?.value.get() as? String ?? ""
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        let tX = center.x
        let tY = center.y
        
        let transform: CGAffineTransform =
            .identity
            .translatedBy(x: tX, y: tY)
        
        let leading = params.main?.leading?.value.get() as? CGFloat ?? 0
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
            
            let textColor = params.main?.textColor?.value.get() as! CGColor
            context.setFillColor(textColor)
            setter.draw(in: $0, textMode: .center, with: map2)
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.value.get() as? CGFloat ?? 0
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
