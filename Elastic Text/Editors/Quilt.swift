//
//  Quilt.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/3/25.
//

import Cocoa

class Quilt: Editor {
    
    let name: String = "Quilt"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .init(name: "Text", value: "HO\\nDU", default: "HO\\nDU"),
            .init(name: "Size", value: 500, range: 0...2000, default: 500),
            .init(name: "Rate", value: 2, range: 0.5...10, default: 2),
            
            .init(name: "Amount X", value: 0, range: 0...1, default: 0), // 10
            .init(name: "Amount Y", value: 0, range: 0...1, default: 0),
            
            .init(name: "Frequency X", value: 0, range: 0.1...10, default: 0),
            .init(name: "Frequency Y", value: 0, range: 0.1...10, default: 0),
            .init(name: "Phase X", value: 0, range: -3.14159...3.14159, default: 0),
            .init(name: "Phase Y", value: 0, range: -3.14159...3.14159, default: 0),
            
            .init(name: "Warp X", value: 0, range: -1...1, default: 0),
            .init(name: "Warp Y", value: 0, range: -1...1, default: 0),
            .init(name: "Leading", value: 0, range: -0.5...0.5, default: 0),
            .init(name: "Text Color", value: NSColor.black, default: NSColor.black),
            .init(name: "BG Color", value: NSColor.white, default: NSColor.white),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        //
        let bgColor = params.main?.bgColor?.value.get() as? NSColor ?? .white
        context.background(bgColor.cgColor, size: size)
        
        //
        let text = params.main?.text?.value.get() as? String ?? ""
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        let tX = center.x
        let tY = center.y

        let transform: CGAffineTransform =
            .identity
            .translatedBy(x: tX, y: tY)

        let leading = params.main?.leading?.value.get() as? CGFloat ?? 0
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, leading: leading)

        let aX = params.main?.amountX?.value.get() as? CGFloat ?? 1
        let aY = params.main?.amountY?.value.get() as? CGFloat ?? 1

        let fX = params.main?.frequencyX?.value.get() as? CGFloat ?? 1
        let fY = params.main?.frequencyY?.value.get() as? CGFloat ?? 1

        let pX = params.main?.phaseX?.value.get() as? CGFloat ?? 1
        let pY = params.main?.phaseY?.value.get() as? CGFloat ?? 1
        
        let deltaX = params.main?.warpX?.value.get() as? CGFloat ?? 0//cos(rate * t)*cos(rate * t)*cos(rate * t)//
        let deltaY = params.main?.warpY?.value.get() as? CGFloat ?? 0//sin(rate * t)*sin(rate * t)*sin(rate * t)//

        context.run(with: transform) {
            //$0.setFillColor(NSColor.blue.withAlphaComponent(0.1).cgColor)
            //$0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)

            let map2: (CGPoint) -> CGPoint = { point in
                let w = setter.size.width
                let h = setter.size.height

                let dx = w * aX * sin(fX * .pi * point.y / w + pX)
                let x = point.x + deltaX * dx

                let dy = h * aY * sin(fY * .pi * point.x / h + pY)
                let y = point.y + deltaY * dy

                return CGPoint(x: x, y: y)
            }

            let textColor = params.main?.textColor?.value.get() as? NSColor ?? .black
            context.setFillColor(textColor.cgColor)
            setter.draw(in: $0, textMode: .center, with: map2)
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.value.get() as? CGFloat ?? 0
        return CTFontCreateWithName("SF Pro Black" as CFString, fontSize, nil)
    }
    
    func drawGrid(context: CGContext, points: [CGPoint], rows: Int, columns: Int) {
        guard rows > 1, columns > 1 else { return }

        // Set line color and width
        context.setLineWidth(1.0)

        // Connect adjacent points in rows (horizontal connections)
        for row in 0..<rows {
            for col in 0..<(columns - 1) {
                let start = points[row * columns + col]
                let end = points[row * columns + col + 1]
                context.move(to: start)
                context.addLine(to: end)
            }
        }

        // Connect adjacent points in columns (vertical connections)
        for col in 0..<columns {
            for row in 0..<(rows - 1) {
                let start = points[row * columns + col]
                let end = points[(row + 1) * columns + col]
                context.move(to: start)
                context.addLine(to: end)
            }
        }

        // Stroke the paths
        context.strokePath()
    }
    
    private func project3DTo2D(_ point: CGPoint3D) -> CGPoint {
        // Perspective projection parameters
        let d: CGFloat = 500 // Distance from the viewer to the projection plane
        let zOffset: CGFloat = 300 // Offset to ensure all z-values are positive
        
        // Apply perspective projection
        let projectedX = point.x * d / (point.z + zOffset)
        let projectedY = point.y * d / (point.z + zOffset)
        
        // Offset to center the cube in the view
//        let offsetX = rect.midX
//        let offsetY = rect.midY
        
        return CGPoint(x: projectedX, y: projectedY)
    }
}
