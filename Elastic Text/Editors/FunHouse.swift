//
//  FunHouse.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/27/25.
//

import Cocoa

class FunHouse: Editor {
    
    let name: String = "Fun House"
    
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
            
            .init(name: "X Pos", value: 0, range: 0...1, default: 0), // 10
            .init(name: "Y Pos", value: 0, range: 0...1, default: 0),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
//        
//        let bgColor = params.main?.bgColor?.value.get() as? NSColor ?? .white
//        context.background(bgColor.cgColor, size: size)
//        
//        // Generate uniformly spaced points
//        let spacingX: CGFloat = 200
//        let spacingY: CGFloat = 200
//        
//        let nX = (size.width / spacingX) + 2
//        let nY = (size.height / spacingY) + 2
//        
//        var points: [GridVertex] = []
//        for i in 0..<Int(nX) {
//            for j in 0..<Int(nY) {
//                let x = CGFloat(i) * spacingX
//                let y = CGFloat(j) * spacingY
//                let isIt = (i == 2 && j == 2)
//                let offX: CGFloat = isIt ? spacingX / 4 : 0
//                let offY: CGFloat = isIt ? spacingY / 4 : 0
//                points.append(
//                    .init(
//                        position: .init(x: x + offX, y: y + offY),
//                        controlX: .init(theta: 0, radius1: spacingX / 3, radius2: spacingX / 3),
//                        controlY: .init(theta: .pi / 2, radius1: spacingY / 3, radius2: spacingY / 3))
//                )
//            }
//        }
//        
//        context.setLineWidth(1)
//        
//        let rows = Int(nX)
//        let columns = Int(nY)
//        // (vertical connections)
//        for row in 0..<rows {
//            for col in 0..<(columns - 1) {
//                let start = points[row * columns + col]
//                let end = points[row * columns + col + 1]
//                context.move(to: start.position)
//                let c1 = start.controlY.control1(start.position)
//                let c2 = end.controlY.control2(end.position)
//                context.addCurve(to: end.position, control1: c1, control2: c2)
//            }
//        }
//        
//        // (horizontal connections)
//        for col in 0..<columns {
//            for row in 0..<(rows - 1) {
//                let start = points[row * columns + col]
//                let end = points[(row + 1) * columns + col]
//                context.move(to: start.position)
//                let c1 = start.controlX.control1(start.position)
//                let c2 = end.controlX.control2(end.position)
//                context.addCurve(to: end.position, control1: c1, control2: c2)
//            }
//        }
//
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
//        context.setFillColor(NSColor.red.cgColor)
//        context.fillEllipse(in: rect)
//        
//        let cc = Int(xPos * size.width / spacingX)
//        let rr = Int(yPos * size.height / spacingY)
//        let xFrac = (xReal - CGFloat(cc) * spacingX) / spacingX
//        let yFrac = (yReal - CGFloat(rr) * spacingY) / spacingY
//
//        //print("x idx: \(cc), y idx: \(rr), xfrac: \(xFrac), yfrac: \(yFrac)")
//        
//        //  vxy
//        let v00 = points[cc * columns + rr]
//        let v10 = points[(cc + 1) * columns + rr]
//        let v01 = points[cc * columns + rr + 1]
//        let v11 = points[(cc + 1) * columns + rr + 1]
//        
//        let ctop = [v00.position, v00.controlX.control1(v00.position), v10.controlX.control2(v10.position), v10.position]
//        let crgt = [v10.position, v10.controlY.control1(v10.position), v11.controlY.control2(v11.position), v11.position]
//        let cbot = [v01.position, v01.controlX.control1(v01.position), v11.controlX.control2(v11.position), v11.position]
//        let clft = [v00.position, v00.controlY.control1(v00.position), v01.controlY.control2(v01.position), v01.position]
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
//        func bezierSurface(controlPoints: [[CGPoint]], ptsLR: [[CGPoint]], u: CGFloat, v: CGFloat) -> CGPoint {
//            // Step 1: Interpolate Bézier curves for rows
//            let rowPoints = controlPoints.map { bezierCurve(controlPoints: $0, t: u) }
//            let controls = ptsLR.map { bezierCurve(controlPoints: $0, t: u) }
//            
//            let newCurve = [rowPoints[0], controls[0], controls[1], rowPoints[1]]
//            
//            // Step 2: Interpolate across the resulting points to find the final point
//            return bezierCurve(controlPoints: newCurve, t: v)
//        }
//        
//        let ctrl: [[CGPoint]] = [
//            [v00.controlY.control1(v00.position), v10.controlY.control1(v10.position)],
//            [v01.controlY.control2(v01.position), v11.controlY.control2(v11.position)]
//        ]
//        
////        let plv = bezierCurve(controlPoints: clft, t: yFrac)
////        let prv = bezierCurve(controlPoints: crgt, t: yFrac)
////        let phu: CGPoint = .init(
////            x: (1 - xFrac) * plv.x + xFrac * prv.x,
////            y: (1 - xFrac) * plv.y + xFrac * prv.y
////        )
//        
//        let phu: CGPoint = bezierSurface(controlPoints: [ctop, cbot], ptsLR: ctrl, u: xFrac, v: yFrac)
//        
////        print("ctop: \(ctop)")
////        print("crgt: \(crgt)")
////        print("cbot: \(cbot)")
////        print("clft: \(clft)")
//        
//        let rint: CGRect = .init(x: phu.x - r, y: phu.y - r, width: 2 * r, height: 2 * r)
//        context.setFillColor(NSColor.blue.cgColor)
//        context.fillEllipse(in: rint)

//        let rate = params.main?.rate?.value.get() as? CGFloat ?? 50
//        
//        let ampX = params.main?.amountX?.value.get() as? CGFloat ?? 0
//        let ampY = params.main?.amountY?.value.get() as? CGFloat ?? 0
//
        let deltaX = params.main?.warpX?.value.get() as? CGFloat ?? 0//cos(rate * t)*cos(rate * t)*cos(rate * t)//
        let deltaY = params.main?.warpY?.value.get() as? CGFloat ?? 0//sin(rate * t)*sin(rate * t)*sin(rate * t)//
//        
//        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
//        let tX = center.x
//        let tY = center.y
//        
//        let transform: CGAffineTransform =
//            .identity
//            .translatedBy(x: tX, y: tY)
//        
//        context.translateBy(x: tX, y: tY)
//        
//        let aaX = 10 * (params.main?.amountX?.value.get() as? CGFloat ?? 1)
//        let aaY = 10 * (params.main?.amountY?.value.get() as? CGFloat ?? 1)
//        let fX = params.main?.frequencyX?.value.get() as? CGFloat ?? 1
//        let fY = params.main?.frequencyY?.value.get() as? CGFloat ?? 1
//        let pX = params.main?.phaseX?.value.get() as? CGFloat ?? 1
//        let pY = params.main?.phaseY?.value.get() as? CGFloat ?? 1
//        let map: (CGPoint) -> CGPoint = { [weak self] point in
//            let w = size.width
//            let h = size.height
//            
//            let bulges: [CGPoint] = [
//                .init(x: -300, y: -300),
//                .init(x: 300, y: 300)
//            ]
//            
//            let depps: [CGPoint] = [
//                .init(x: 0, y: 0),
//                //.init(x: -100, y: 300)
//            ]
//            
//            var z: CGFloat = .zero
//            var i: CGFloat = 1
//            for p in depps {
//                let dx = point.x - p.x
//                let dy = point.y - p.y
//                z -= i * aaY * sqrt(dx * dx + dy * dy)
//                i += 1
//            }
//            for p in bulges {
//                let dx = point.x - p.x
//                let dy = point.y - p.y
//                z += i * aaX * sqrt(dx * dx + dy * dy)
//                i += 1
//            }
//            //z /= CGFloat(bulges.count)
//            
//            //z /= CGFloat(depps.count)
//            
//            
//            //let z = aaX * cos(fX * .pi * point.x / w + pX) + aaY * sin(fY * .pi * point.y / h + pY)
//            
//            let proj = self?.project3DTo2D(.init(x: point.x, y: point.y, z: z)) ?? .zero
//            
//            return CGPoint(x: proj.x, y: proj.y)
//        }
//        let transformed = points.map { map($0) }
//        
//        context.setStrokeColor(NSColor.red.cgColor)
//        drawGrid(context: context, points: transformed, rows: Int(nX), columns: Int(nY))
        
//        let text = params.main?.text?.value.get() as? String ?? ""
//        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
//        let tX = center.x
//        let tY = center.y
//        
//        let transform: CGAffineTransform =
//            .identity
//            .translatedBy(x: tX, y: tY)
//        
//        let leading = params.main?.leading?.value.get() as? CGFloat ?? 0
//        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, leading: leading)
//        
//        let aX = params.main?.amountX?.value.get() as? CGFloat ?? 1
//        let aY = params.main?.amountY?.value.get() as? CGFloat ?? 1
//        
//        let fX = params.main?.frequencyX?.value.get() as? CGFloat ?? 1
//        let fY = params.main?.frequencyY?.value.get() as? CGFloat ?? 1
//        
//        let pX = params.main?.phaseX?.value.get() as? CGFloat ?? 1
//        let pY = params.main?.phaseY?.value.get() as? CGFloat ?? 1
//        
//        context.run(with: transform) {
//            //$0.setFillColor(NSColor.blue.withAlphaComponent(0.1).cgColor)
//            //$0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
//            
//            let map2: (CGPoint) -> CGPoint = { point in
//                let w = setter.size.width
//                let h = setter.size.height
//                
//                let dx = w * aX * sin(fX * .pi * point.y / w + pX)
//                let x = point.x + deltaX * dx
//                
//                let dy = h * aY * sin(fY * .pi * point.x / h + pY)
//                let y = point.y + deltaY * dy
//                
//                return CGPoint(x: x, y: y)
//            }
//            
//            let textColor = params.main?.textColor?.value.get() as? NSColor ?? .black
//            context.setFillColor(textColor.cgColor)
//            setter.draw(in: $0, textMode: .center, with: map2)
//        }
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

struct ControlPoints {
    let theta: CGFloat
    let radius1: CGFloat // trailing
    let radius2: CGFloat // leading
    
    /// trailing
    func control1(_ center: CGPoint) -> CGPoint {
        return .init(x: center.x + radius1 * cos(theta), y: center.y + radius1 * sin(theta))
    }
    
    /// leading
    func control2(_ center: CGPoint) -> CGPoint {
        return .init(x: center.x + radius2 * cos(theta + .pi), y: center.y + radius2 * sin(theta + .pi))
    }
}

struct GridVertex {
    
    let position: CGPoint
    
//    let controlX: ControlPoints
//    let controlY: ControlPoints
}
