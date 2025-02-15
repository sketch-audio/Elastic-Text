//
//  Cube.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import CoreGraphics
import CoreText

class Cube: Editor {
    
    let name: String = "Cube"
    
    let params: AllParameters = .init(groups: [
        .init(name: "Main", parameters: [
            .string(name: "Text", value: "ABC", defaultValue: "Hello, world."),
            .float(name: "Size", value: 100, range: 0...500, defaultValue: 100),
            .float(name: "Tracking", value: 0, range: -10...10, defaultValue: 0),
            .float(name: "Leading", value: 0, range: -0.25...0.25, defaultValue: 0),
            .boolean(name: "Debug", value: false, defaultValue: false),
            .float(name: "Z Depth", value: 0, range: -500...500, defaultValue: 0),
            .float(name: "Yaw", value: 0, range: -90...90, defaultValue: 0),
            .float(name: "Pitch", value: 0, range: -90...90, defaultValue: 0),
            .float(name: "Roll", value: 0, range: -90...90, defaultValue: 0),
            .float(name: "Projection Depth", value: 500, range: 100...1000, defaultValue: 500)
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        //
        context.background(.white, size: size)
        
//        let rect: CGRect = .init(x: 0, y: 0, width: size.width, height: size.height)
//
//        // Define the cube vertices in 3D space (x, y, z)
//        let size: CGFloat = params.main?.size?.asFloat() ?? 200
//        let vertices = [
//            CGPoint3D(x: -size, y: -size, z: -size),
//            CGPoint3D(x: size, y: -size, z: -size),
//            CGPoint3D(x: size, y: size, z: -size),
//            CGPoint3D(x: -size, y: size, z: -size),
//            CGPoint3D(x: -size, y: -size, z: size),
//            CGPoint3D(x: size, y: -size, z: size),
//            CGPoint3D(x: size, y: size, z: size),
//            CGPoint3D(x: -size, y: size, z: size),
//        ]
//        
//        let yaw = params.main?.yaw?.asFloat() ?? 0
//        let pitch = params.main?.pitch?.asFloat() ?? 0
//        let roll = params.main?.roll?.asFloat() ?? 0
//
//        // Apply camera rotation to the vertices
//        let rotatedVertices = vertices.map { rotate3DPoint($0, yaw: yaw, pitch: pitch, roll: roll) }
//        
//        // Project the rotated vertices onto 2D space
//        let projectedVertices = rotatedVertices.map { project3DTo2D($0, rect: rect) }
//        
//        // Define the edges of the cube (pairs of vertex indices)
//        let edges = [
//            (0, 1), (1, 2), (2, 3), (3, 0), // Back face
//            (4, 5), (5, 6), (6, 7), (7, 4), // Front face
//            (0, 4), (1, 5), (2, 6), (3, 7)  // Connecting edges
//        ]
//        
//        // Draw the edges
//        context.setStrokeColor(.black)
//        context.setLineWidth(2.0)
//        
//        for edge in edges {
//            let start = projectedVertices[edge.0]
//            let end = projectedVertices[edge.1]
//            context.move(to: start)
//            context.addLine(to: end)
//        }
//        
//        context.strokePath()
        
        let z0 = params.main?.zDepth?.asFloat() ?? 0
        let yaw = params.main?.yaw?.asFloat() ?? 0
        let pitch = params.main?.pitch?.asFloat() ?? 0
        let roll = params.main?.roll?.asFloat() ?? 0
        let depth = params.main?.projectionDepth?.asFloat() ?? 500

        let text = params.main?.text?.asString() ?? ""
        let tracking = params.main?.tracking?.asFloat() ?? 0
        let leading = params.main?.leading?.asFloat() ?? 0
        let debug = params.main?.debug?.asBool() ?? false
        
        let setter: Typesetter = .init(text: text, t: t, with: resolveFont, tracking: tracking, leading: leading, alignment: .center)
        
        let center: CGPoint = .init(x: size.width / 2, y: size.height / 2)
        let tX = center.x
        let tY = center.y
        
        let transform: CGAffineTransform =
            .identity
            .translatedBy(x: tX, y: tY)
        
        context.run(with: transform) {
            //
            let map: Map2D = {
                let tx: CGAffineTransform = .init(translationX: -setter.size.width / 2, y: -setter.size.height / 2)
                let p0 = $0.applying(tx)
                let pHat = project2D(rotateCamera(embed3D(p0, z: z0), yaw: yaw, pitch: pitch, roll: roll), depth: depth)
                return pHat.applying(tx.inverted())
            }
            
            if debug {
                let blue: CGColor = .init(red: 0, green: 0, blue: 1, alpha: 0.1)
                $0.setFillColor(blue)
                $0.rect(x: 0, y: 0, w: setter.size.width, h: setter.size.height, mode: .center)
            }
            
            $0.setFillColor(.black)
            $0.setStrokeColor(.black)
            $0.setLineWidth(1)
            setter.draw(in: $0, rectMode: .center, with: map, debug: debug)
        }
    }
    
    func rotate3DPoint(_ point: CGPoint3D, yaw: CGFloat, pitch: CGFloat, roll: CGFloat) -> CGPoint3D {
        // Convert angles to radians
        let yawRad = yaw * .pi / 180
        let pitchRad = pitch * .pi / 180
        let rollRad = roll * .pi / 180
        
        // Rotation around the Y-axis (yaw)
        let x1 = point.x * cos(yawRad) - point.z * sin(yawRad)
        let z1 = point.x * sin(yawRad) + point.z * cos(yawRad)
        
        // Rotation around the X-axis (pitch)
        let y1 = point.y * cos(pitchRad) - z1 * sin(pitchRad)
        let z2 = point.y * sin(pitchRad) + z1 * cos(pitchRad)
        
        // Rotation around the Z-axis (roll)
        let x2 = x1 * cos(rollRad) - y1 * sin(rollRad)
        let y2 = x1 * sin(rollRad) + y1 * cos(rollRad)
        
        return CGPoint3D(x: x2, y: y2, z: z2)
    }
    
    private func project3DTo2D(_ point: CGPoint3D, rect: CGRect) -> CGPoint {
        // Perspective projection parameters
        let d: CGFloat = 500 // Distance from the viewer to the projection plane
        let zOffset: CGFloat = 300 // Offset to ensure all z-values are positive
        
        // Apply perspective projection
        let projectedX = point.x * d / (point.z + zOffset)
        let projectedY = point.y * d / (point.z + zOffset)
        
        // Offset to center the cube in the view
        let offsetX = rect.midX
        let offsetY = rect.midY
        
        return CGPoint(x: projectedX + offsetX, y: projectedY + offsetY)
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        let fontSize = params.main?.size?.asFloat() ?? 0
        return CTFontCreateWithName("SF Pro" as CFString, fontSize, nil)
    }
}

func embed3D(_ point: CGPoint, z: CGFloat) -> CGPoint3D {
    return .init(x: point.x, y: point.y, z: z)
}

func rotateCamera(_ point: CGPoint3D, yaw: CGFloat, pitch: CGFloat, roll: CGFloat) -> CGPoint3D {
    // Convert angles to radians
    let yawRad = yaw * .pi / 180
    let pitchRad = pitch * .pi / 180
    let rollRad = roll * .pi / 180
    
    // Rotation around the Y-axis (yaw)
    let x1 = point.x * cos(yawRad) - point.z * sin(yawRad)
    let z1 = point.x * sin(yawRad) + point.z * cos(yawRad)
    
    // Rotation around the X-axis (pitch)
    let y1 = point.y * cos(pitchRad) - z1 * sin(pitchRad)
    let z2 = point.y * sin(pitchRad) + z1 * cos(pitchRad)
    
    // Rotation around the Z-axis (roll)
    let x2 = x1 * cos(rollRad) - y1 * sin(rollRad)
    let y2 = x1 * sin(rollRad) + y1 * cos(rollRad)
    
    return .init(x: x2, y: y2, z: z2)
}

func project2D(_ point: CGPoint3D, depth: CGFloat) -> CGPoint {
    let z = max(point.z + depth, 1)
    return .init(x: depth * point.x / z, y: depth * point.y / z)
}
