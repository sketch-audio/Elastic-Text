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
            .init(name: "Size", value: 100, range: 0...500, default: 100),
            .init(name: "Yaw", value: 0, range: -90...90, default: 0),
            .init(name: "Pitch", value: 0, range: -90...90, default: 0),
            .init(name: "Roll", value: 0, range: -90...90, default: 0),
        ])
    ])
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        
        let rect: CGRect = .init(x: 0, y: 0, width: size.width, height: size.height)
        
        context.background(.white, size: size)
        
        // Define the cube vertices in 3D space (x, y, z)
        let size: CGFloat = params.main?.size?.value.get() as? CGFloat ?? 100
        let vertices = [
            CGPoint3D(x: -size, y: -size, z: -size),
            CGPoint3D(x: size, y: -size, z: -size),
            CGPoint3D(x: size, y: size, z: -size),
            CGPoint3D(x: -size, y: size, z: -size),
            CGPoint3D(x: -size, y: -size, z: size),
            CGPoint3D(x: size, y: -size, z: size),
            CGPoint3D(x: size, y: size, z: size),
            CGPoint3D(x: -size, y: size, z: size),
        ]
        
        let yaw = params.main?.yaw?.value.get() as? CGFloat ?? 0
        let pitch = params.main?.pitch?.value.get() as? CGFloat ?? 0
        let roll = params.main?.roll?.value.get() as? CGFloat ?? 0

        // Apply camera rotation to the vertices
        let rotatedVertices = vertices.map { rotate3DPoint($0, yaw: yaw, pitch: pitch, roll: roll) }
        
        // Project the rotated vertices onto 2D space
        let projectedVertices = rotatedVertices.map { project3DTo2D($0, rect: rect) }
        
        // Define the edges of the cube (pairs of vertex indices)
        let edges = [
            (0, 1), (1, 2), (2, 3), (3, 0), // Back face
            (4, 5), (5, 6), (6, 7), (7, 4), // Front face
            (0, 4), (1, 5), (2, 6), (3, 7)  // Connecting edges
        ]
        
        // Draw the edges
        context.setStrokeColor(.black)
        context.setLineWidth(2.0)
        
        for edge in edges {
            let start = projectedVertices[edge.0]
            let end = projectedVertices[edge.1]
            context.move(to: start)
            context.addLine(to: end)
        }
        
        context.strokePath()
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
        let fontSize = params.main?.size?.value.get() as? CGFloat ?? 0
        return CTFontCreateWithName("SF Pro" as CFString, fontSize, nil)
    }
}

// A helper struct for 3D points
struct CGPoint3D {
    var x: CGFloat
    var y: CGFloat
    var z: CGFloat
}
