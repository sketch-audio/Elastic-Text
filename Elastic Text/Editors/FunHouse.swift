//
//  FunHouse.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/27/25.
//

import CoreGraphics
import CoreText

class FunHouse: Editor {
    
    private static let fonts: [String] = [
        "SF Pro",
        "OrbitMaxenceDuterne-Regular",
        "SpaceGrotesk-Medium",
        "Sporting Grotesque",
        "Poppins-Medium"
    ]
    
    let name: String = "Fun House"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "HO\\nDU", defaultValue: "HO\\nDU"),
            .indexed(name: "Font", value: 0, valueStrings: FunHouse.fonts, defaultValue: 0),
            .float(name: "Size", value: 500, range: 0...2000, defaultValue: 500),
            .float(name: "Offset X", value: 0, range: -1000...1000, defaultValue: 0),
            .float(name: "Offset Y", value: 0, range: -2000...2000, defaultValue: 0),
            .float(name: "Rotation", value: 0, range: -360...360, defaultValue: 0),
            .float(name: "Shear X", value: 0, range: -2...2, defaultValue: 0),
            .float(name: "Tracking", value: 0, range: -25...25, defaultValue: 0),
            .float(name: "Leading", value: 0, range: -0.5...0.5, defaultValue: 0),
            .color(name: "Text Color", value: .black, defaultValue: .black),
            .color(name: "BG Color", value: .white, defaultValue: .white),
        ])
    ])
    
    var bezierGrid: BezierGrid? = .init(rows: 6, cols: 4)
    
    init() {
        FontLoader.registerFont(named: "OrbitMaxenceDuterne-Regular", ext: "ttf")
        FontLoader.registerFont(named: "SpaceGrotesk-Medium", ext: "ttf")
        FontLoader.registerFont(named: "SportingGrotesque-Regular", ext: "ttf")
        FontLoader.registerFont(named: "Poppins-Medium", ext: "ttf")
    }
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        let bgColor = params.main?.bgColor?.asColor() ?? .white
        context.background(bgColor, size: size)
        
        //
        let text = params.main?.text?.asString() ?? ""
        let tracking = params.main?.tracking?.asFloat() ?? 0
        let leading = params.main?.leading?.asFloat() ?? 0
        
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, tracking: tracking, leading: leading)
        
        //
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        
        let xOff = params.main?.offsetX?.asFloat() ?? 0
        let yOff = params.main?.offsetY?.asFloat() ?? 0
        let rotation = params.main?.rotation?.asFloat() ?? 0
        let shear = params.main?.shearX?.asFloat() ?? 0
        
        // Setter has to be in corner mode.
        let tX = center.x + xOff - setter.size.width / 2
        let tY = center.y + yOff - setter.size.height / 2
        
        let textCenter: CGPoint = .init(x: setter.size.width / 2, y: setter.size.height / 2)
        
        let transform: CGAffineTransform =
            .identity
            .shearedHorizontally(by: -shear, about: center.y + yOff)
            .translatedBy(x: tX, y: tY)
            .rotated(by: CGFloat.pi * -rotation / 180, about: textCenter)

        context.run(with: transform) {
            
            let map: Map2D = { [weak self] point in
                guard let self else { return .zero }
                let untransformed = point.applying(transform)
                let mapped = remap(untransformed, in: size)
                let retransformed = mapped.applying(transform.inverted())
                return retransformed
            }
            
            //
            let textColor = params.main?.textColor?.asColor() ?? .black
            context.setFillColor(textColor)
            context.setStrokeColor(textColor)
            context.setLineWidth(1)
            
            //
            setter.draw(in: $0, rectMode: .corner, with: map)
        }
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        //
        let index = params.main?.font?.asIndex() ?? 0
        let fontName = Self.fonts[index]
        
        let fontSize = params.main?.size?.asFloat() ?? 0
        return CTFontCreateWithName(fontName as CFString, fontSize, nil)
    }
    
    private func remap(_ point: CGPoint, in size: CGSize) -> CGPoint {
        guard let bezierGrid else { return point }
        
        let xReal = point.x
        let yReal = point.y
        
        let rows = bezierGrid.rows
        let cols = bezierGrid.cols
        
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
        
        if xi < 0 || yi < 0 || xi + 1 >= cols || yi + 1 >= rows  {
            return point
        }
        
        let idx = bezierGrid.index(row: yi, col: xi)
        
        let v00 = bezierGrid.grid[idx]
        let v10 = bezierGrid.grid[idx + 1]
        let v01 = bezierGrid.grid[idx + cols]
        let v11 = bezierGrid.grid[idx + cols + 1]
        
        // The interior control points will be the missing vertex of a parallelogram.
        let c5 = v00.bottomControlPoint + v00.trailingControlPoint - v00.position
        let c6 = v10.bottomControlPoint + v10.leadingControlPoint - v10.position
        let c9 = v01.topControlPoint + v01.trailingControlPoint - v01.position
        let c10 = v11.topControlPoint + v11.leadingControlPoint - v11.position
        
        // Set up the four bezier curves.
        let c0_3 = [v00.position, v00.trailingControlPoint, v10.leadingControlPoint, v10.position]
        let c4_7 = [v00.bottomControlPoint, c5, c6, v10.bottomControlPoint]
        let c8_11 = [v01.topControlPoint, c9, c10, v11.topControlPoint]
        let c12_15 = [v01.position, v01.trailingControlPoint, v11.leadingControlPoint, v11.position]
        
        let pHat = bezierSurface(controlPoints: [c0_3, c4_7, c8_11, c12_15], u: u, v: v)
        return pHat.fromUnit(to: size)
    }
    
    // Function to evaluate a Bézier curve using De Casteljau's algorithm
    private func bezierCurve(controlPoints: [CGPoint], t: CGFloat) -> CGPoint {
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
    private func bezierSurface(controlPoints: [[CGPoint]], u: CGFloat, v: CGFloat) -> CGPoint {
        // Step 1: Interpolate Bézier curves for rows
        let rowPoints = controlPoints.map { bezierCurve(controlPoints: $0, t: u) }
        
        // Step 2: Interpolate across the resulting points to find the final point
        return bezierCurve(controlPoints: rowPoints, t: v)
    }
}
