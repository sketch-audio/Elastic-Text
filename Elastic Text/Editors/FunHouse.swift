//
//  FunHouse.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/27/25.
//

import CoreGraphics
import CoreText

class FunHouse: Editor {
    
    let name: String = "Fun House"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .init(name: "Text", value: "HO\\nDU", default: "HO\\nDU"),
            .init(name: "Size", value: 500, range: 0...2000, default: 500),
//            .init(name: "Rate", value: 2, range: 0.5...10, default: 2),
//            
//            .init(name: "Amount X", value: 0, range: 0...1, default: 0), // 10
//            .init(name: "Amount Y", value: 0, range: 0...1, default: 0),
//            
//            .init(name: "Frequency X", value: 0, range: 0.1...10, default: 0),
//            .init(name: "Frequency Y", value: 0, range: 0.1...10, default: 0),
//            .init(name: "Phase X", value: 0, range: -3.14159...3.14159, default: 0),
//            .init(name: "Phase Y", value: 0, range: -3.14159...3.14159, default: 0),
//            
//            .init(name: "Warp X", value: 0, range: -1...1, default: 0),
//            .init(name: "Warp Y", value: 0, range: -1...1, default: 0),
            .init(name: "Offset X", value: 0, range: -1000...1000, default: 0), // 10
            .init(name: "Offset Y", value: 0, range: -2000...2000, default: 0),
            .init(name: "Leading", value: 0, range: -0.5...0.5, default: 0),
            .init(name: "Text Color", value: .black, default: .black),
            .init(name: "BG Color", value: .white, default: .white),
            
//            .init(name: "X Pos", value: 0, range: 0...1, default: 0), // 10
//            .init(name: "Y Pos", value: 0, range: 0...1, default: 0),
            .init(name: "Bezier Grid",
                  value: FunHouse.createGrid(rows: 6, cols: 4) as Any,
                  default: FunHouse.createGrid(rows: 6, cols: 4) as Any),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        let bgColor = params.main?.bgColor?.value.get() as! CGColor
        context.background(bgColor, size: size)
        
//        // Vertices
//        let cols: Int = 6
//        let rows: Int = 10
//        
//        let spacingX: CGFloat = size.width / CGFloat(cols - 1)
//        let spacingY: CGFloat = size.height / CGFloat(rows - 1)
//        
//        var points: [BezierVertex] = []
//        for row in 0..<rows {
//            for col in 0..<cols {
//                //
//                let x = CGFloat(col) * spacingX
//                let y = CGFloat(row) * spacingY
//                
//                //
//                let isIt = (col == 2 && row == 2)
//                let offX: CGFloat = isIt ? spacingX / 4 : 0
//                let offY: CGFloat = isIt ? spacingY / 4 : 0
//                
//                let origin: CGPoint = .init(x: x + offX, y: y + offY)
//                
//                points.append(
//                    .init(
//                        position: origin,
//                        leadingControlPoint: .init(r: spacingX / 3, theta: .pi, relativeTo: origin),
//                        topControlPoint: .init(r: spacingY / 3, theta: .pi / 2, relativeTo: origin),
//                        trailingControlPoint: .init(r: spacingX / 3, theta: .zero, relativeTo: origin),
//                        bottomControlPoint: .init(r: spacingY / 3, theta: 3 * .pi / 2, relativeTo: origin)
//                    )
//                )
//            }
//        }
//        
//        context.setLineWidth(1)
//        
//        //
//        for row in 0..<rows {
//            for col in 0..<cols {
//                // get index
//                let idx = row * cols + col
//
//                // vertical connections
//                if row < rows - 1 {
//                    let start = points[idx]
//                    let end = points[idx + cols] // point below
//                    context.move(to: start.position)
//                    let c1 = start.bottomControlPoint
//                    let c2 = end.topControlPoint
//                    context.addCurve(to: end.position, control1: c1, control2: c2)
//                }
//                
//                // horizontal connections
//                if col < cols - 1 {
//                    let start = points[idx]
//                    let end = points[idx + 1] // point trailing
//                    context.move(to: start.position)
//                    let c1 = start.trailingControlPoint
//                    let c2 = end.leadingControlPoint
//                    context.addCurve(to: end.position, control1: c1, control2: c2)
//                }
//            }
//        }
        
        let grid = params.main?.bezierGrid?.value.get() as? [[BezierVertex]] ?? [[]]
        
        let offX = params.main?.offsetX?.value.get() as? CGFloat ?? 0
        let offY = params.main?.offsetY?.value.get() as? CGFloat ?? 0
        
        let map: (CGPoint) -> CGPoint = { [weak self] point in
            let tp: CGPoint = .init(x: point.x + offX, y: point.y - offY)
            let mp = self?.remap(tp, vertices: grid, in: size) ?? .zero
            let ip: CGPoint = .init(x: mp.x - offX, y: mp.y + offY)
            return ip
        }
        
        //
        let text = params.main?.text?.value.get() as? String ?? ""
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
//        let tX = center.x
//        let tY = center.y
        
        let transform: CGAffineTransform =
            .identity
            .translatedBy(x: offX, y: offY)
        
        let leading = params.main?.leading?.value.get() as? CGFloat ?? 0
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, leading: leading)
        context.run(with: transform) {
//            let blue: CGColor = .init(red: 0, green: 0, blue: 1, alpha: 0.1)
//            $0.setFillColor(blue)
//            $0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
            
            let textColor = params.main?.textColor?.value.get() as! CGColor
            context.setFillColor(textColor)
            setter.draw(in: $0, textMode: .left, with: map)
        }

//        // Stroke the paths
//        context.strokePath()
//        
//        let xPos = params.main?.xPos?.value.get() as? CGFloat ?? 0
//        let yPos = params.main?.yPos?.value.get() as? CGFloat ?? 0
//        let r: CGFloat = 5
//        
//        let xReal = xPos * size.width
//        let yReal = yPos * size.height
//        
//        let rect: CGRect = .init(x: xReal - r, y: yReal - r, width: 2 * r, height: 2 * r)
//        context.setFillColor(.red)
//        context.fillEllipse(in: rect)
//        
//        let cf = xReal / spacingX
//        let ci = floor(cf)
//        
//        let rf = yReal / spacingY
//        let ri = floor(rf)
//        
//        let u = cf - ci
//        let v = rf - ri
//        
//        //  vxy
//        let idx = Int(ri) * cols + Int(ci)
//        let v00 = points[idx]
//        let v10 = points[idx + 1]
//        let v01 = points[idx + cols]
//        let v11 = points[idx + cols + 1]
//        
//        // The interior control points will be the missing vertex of a parallelogram.
//        let c5 = v00.bottomControlPoint + v00.trailingControlPoint - v00.position
//        let c6 = v10.bottomControlPoint + v10.leadingControlPoint - v10.position
//        let c9 = v01.topControlPoint + v01.trailingControlPoint - v01.position
//        let c10 = v11.topControlPoint + v11.leadingControlPoint - v11.position
//        
//        // Setup the four bezier curves.
//        let c0_3 = [v00.position, v00.trailingControlPoint, v10.leadingControlPoint, v10.position]
//        let c4_7 = [v00.bottomControlPoint, c5, c6, v10.bottomControlPoint]
//        let c8_11 = [v01.topControlPoint, c9, c10, v11.topControlPoint]
//        let c12_15 = [v01.position, v01.trailingControlPoint, v11.leadingControlPoint, v11.position]
//        
//        // Function to evaluate a Bézier curve using De Casteljau's algorithm
//        func bezierCurve(controlPoints: [CGPoint], t: CGFloat) -> CGPoint {
//            var points = controlPoints
//            let n = points.count
//            for r in 1..<n {
//                for i in 0..<(n - r) {
//                    points[i] = CGPoint(
//                        x: (1 - t) * points[i].x + t * points[i + 1].x,
//                        y: (1 - t) * points[i].y + t * points[i + 1].y
//                    )
//                }
//            }
//            return points[0]
//        }
//        
//        // Function to interpolate a point on a Bézier surface
//        func bezierSurface(controlPoints: [[CGPoint]], u: CGFloat, v: CGFloat) -> CGPoint {
//            // Step 1: Interpolate Bézier curves for rows
//            let rowPoints = controlPoints.map { bezierCurve(controlPoints: $0, t: u) }
//            
//            // Step 2: Interpolate across the resulting points to find the final point
//            return bezierCurve(controlPoints: rowPoints, t: v)
//        }
//        
//        let phu: CGPoint = bezierSurface(controlPoints: [c0_3, c4_7, c8_11, c12_15], u: u, v: v)
//        let rint: CGRect = .init(x: phu.x - r, y: phu.y - r, width: 2 * r, height: 2 * r)
//        context.setFillColor(.blue)
//        context.fillEllipse(in: rint)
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
    
    static func createGrid(rows: Int, cols: Int) -> [[BezierVertex]] {
        (0..<rows).map { row in
            (0..<cols).map { col in
                // All positions normalized.
                let spacingX = 1 / (3 * CGFloat(cols - 1))
                let spacingY = 1 / (3 * CGFloat(rows - 1))
                let position = CGPoint(x: CGFloat(col) / CGFloat(cols - 1), y: CGFloat(row) / CGFloat(rows - 1))
                
                return BezierVertex(
                    position: position,
                    leadingControlPoint: CGPoint(x: position.x - spacingX, y: position.y),
                    topControlPoint: CGPoint(x: position.x, y: position.y - spacingY),
                    trailingControlPoint: CGPoint(x: position.x + spacingX, y: position.y),
                    bottomControlPoint: CGPoint(x: position.x, y: position.y + spacingY)
                )
            }
        }
    }
    
    func remap(_ point: CGPoint, vertices: [[BezierVertex]], in size: CGSize) -> CGPoint {
        let xReal = point.x
        let yReal = -1 * point.y
        
        let rows = vertices.count
        let cols = vertices[0].count
        
        let spacingX: CGFloat = size.width / CGFloat(cols - 1)
        let spacingY: CGFloat = size.height / CGFloat(rows - 1)
        
        let cf = xReal / spacingX
        let ci = floor(cf)
        
        let rf = yReal / spacingY
        let ri = floor(rf)
        
        let u = cf - ci
        let v = rf - ri
        
        //  vxy
        let xi = Int(ci)
        let yi = Int(ri)
        
        if xReal < 0 || yReal < 0 || xi + 1 >= cols || yi + 1 >= rows  {
            return point
        }
        
        let v00 = vertices[yi][xi]
        let v10 = vertices[yi][xi + 1]
        let v01 = vertices[yi + 1][xi]
        let v11 = vertices[yi + 1][xi + 1]
        
        // The interior control points will be the missing vertex of a parallelogram.
        let c5 = v00.bottomControlPoint.fromUnit(to: size) + v00.trailingControlPoint.fromUnit(to: size) - v00.position.fromUnit(to: size)
        let c6 = v10.bottomControlPoint.fromUnit(to: size) + v10.leadingControlPoint.fromUnit(to: size) - v10.position.fromUnit(to: size)
        let c9 = v01.topControlPoint.fromUnit(to: size) + v01.trailingControlPoint.fromUnit(to: size) - v01.position.fromUnit(to: size)
        let c10 = v11.topControlPoint.fromUnit(to: size) + v11.leadingControlPoint.fromUnit(to: size) - v11.position.fromUnit(to: size)
        
        // Setup the four bezier curves.
        let c0_3 = [v00.position.fromUnit(to: size), v00.trailingControlPoint.fromUnit(to: size), v10.leadingControlPoint.fromUnit(to: size), v10.position.fromUnit(to: size)]
        let c4_7 = [v00.bottomControlPoint.fromUnit(to: size), c5, c6, v10.bottomControlPoint.fromUnit(to: size)]
        let c8_11 = [v01.topControlPoint.fromUnit(to: size), c9, c10, v11.topControlPoint.fromUnit(to: size)]
        let c12_15 = [v01.position.fromUnit(to: size), v01.trailingControlPoint.fromUnit(to: size), v11.leadingControlPoint.fromUnit(to: size), v11.position.fromUnit(to: size)]
        
        // Function to evaluate a Bézier curve using De Casteljau's algorithm
        func bezierCurve(controlPoints: [CGPoint], t: CGFloat) -> CGPoint {
            var points = controlPoints
            let n = points.count
            for r in 1..<n {
                for i in 0..<(n - r) {
                    points[i] = CGPoint(
                        x: (1 - t) * points[i].x + t * points[i + 1].x,
                        y: (1 - t) * points[i].y + t * points[i + 1].y
                    )
                }
            }
            return points[0]
        }
        
        // Function to interpolate a point on a Bézier surface
        func bezierSurface(controlPoints: [[CGPoint]], u: CGFloat, v: CGFloat) -> CGPoint {
            // Step 1: Interpolate Bézier curves for rows
            let rowPoints = controlPoints.map { bezierCurve(controlPoints: $0, t: u) }
            
            // Step 2: Interpolate across the resulting points to find the final point
            return bezierCurve(controlPoints: rowPoints, t: v)
        }
        
        let phat = bezierSurface(controlPoints: [c0_3, c4_7, c8_11, c12_15], u: u, v: v)
        return .init(x: phat.x, y: -1 * phat.y)
    }
}
