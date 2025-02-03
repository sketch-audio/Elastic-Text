//
//  BezierCurveView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/28/25.
//

import SwiftUI

struct BezierCurveView: View {
    @State private var startPoint = CGPoint(x: 50, y: 300)
    @State private var endPoint = CGPoint(x: 300, y: 300)
    @State private var controlPoint1 = CGPoint(x: 150, y: 200)
    @State private var controlPoint2 = CGPoint(x: 200, y: 300)
    
    var body: some View {
        ZStack {
            // Draw the Bézier curve
            Path { path in
                path.move(to: startPoint)
                path.addCurve(to: endPoint, control1: controlPoint1, control2: controlPoint2)
            }
            .stroke(Color.blue, lineWidth: 2)
            
            // Draw the lines connecting the control points
            Path { path in
                path.move(to: startPoint)
                path.addLine(to: controlPoint1)
                path.move(to: endPoint)
                path.addLine(to: controlPoint2)
            }
            .stroke(Color.gray, style: StrokeStyle(lineWidth: 1, dash: [5, 5]))
            
            // Points and control points
//            DraggableCircle(position: $startPoint, color: .green)
//            DraggableCircle(position: $endPoint, color: .red)
//            DraggableCircle(position: $controlPoint1, color: .orange)
//            DraggableCircle(position: $controlPoint2, color: .purple)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        //.background(Color(white: 0.95))
    }
}

struct DraggableCircle: View {
    @Binding var position: CGPoint
    var frame: CGSize
    var color: Color
    let size: CGFloat = 20
    
    var body: some View {
        SwiftUI.Circle()
            .fill(color)
            .frame(width: size, height: size)
            .position(position)
            .gesture(
                DragGesture()
                    .onChanged { gesture in
                        let normX = gesture.location.x / frame.width
                        let normY = gesture.location.y / frame.height
                        position = .init(x: normX, y: normY)
                    }
            )
            .shadow(radius: 3)
    }
}

struct BezierCurveGridView: View {
    // Grid dimensions
    let rows = 4
    let columns = 4
    
    // Control point offset
    @State private var controlPointOffset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            let cellWidth = geometry.size.width / CGFloat(columns)
            let cellHeight = geometry.size.height / CGFloat(rows)
            
            ZStack {
                ForEach(0..<rows) { row in
                    ForEach(0..<columns) { column in
                        // Calculate positions
                        let startPoint = CGPoint(x: CGFloat(column) * cellWidth, y: CGFloat(row) * cellHeight)
                        let endPoint = CGPoint(x: CGFloat(column) * cellWidth, y: CGFloat(row + 1) * cellHeight)
                        let controlPoint1 = CGPoint(x: startPoint.x + controlPointOffset, y: startPoint.y)
                        let controlPoint2 = CGPoint(x: endPoint.x - controlPointOffset, y: endPoint.y)
                        
                        // Draw the Bézier curve
                        Path { path in
                            path.move(to: startPoint)
                            path.addCurve(to: endPoint, control1: controlPoint1, control2: controlPoint2)
                        }
                        .stroke(Color.blue, lineWidth: 2)
                        
                        let px = {
                            let startPoint = CGPoint(x: CGFloat(column) * cellWidth, y: CGFloat(row) * cellHeight)
                            let endPoint = CGPoint(x: CGFloat(column + 1) * cellWidth, y: CGFloat(row) * cellHeight)
                            let controlPoint1 = CGPoint(x: startPoint.x, y: startPoint.y + controlPointOffset)
                            let controlPoint2 = CGPoint(x: endPoint.x, y: endPoint.y - controlPointOffset)
                            
                            // Draw the Bézier curve
                            return Path { path in
                                path.move(to: startPoint)
                                path.addCurve(to: endPoint, control1: controlPoint1, control2: controlPoint2)
                            }
                        }()
                            
                        px.stroke(Color.blue, lineWidth: 2)
                    }
                }
            }
        }
        .background(Color(white: 0.95))
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    controlPointOffset = gesture.location.x / 10 // Adjust offset interactively
                }
        )
    }
}

struct DraggableBezierCurveGridView: View {
    // Grid dimensions
    let rows = 4
    let columns = 4
    
    // Grid points (2D array stored as a flat array)
    @State private var points: [CGPoint] = []
    
    init() {
        let startPositions = (0..<(rows * columns)).map { index in
            let row = index / columns
            let col = index % columns
            let point: CGPoint = .init(x: CGFloat(col) / CGFloat(columns - 1), y: CGFloat(row) / CGFloat(rows - 1))
            //let vertex: GridVertex = .init(position: point)
            return point
        }
        _points = State(initialValue: startPositions) // ✅ This works!
    }
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                let _ = { print(points.count) }()
                ForEach(points.indices, id: \.self) { index in
                    let vertex = points[index]
                    let r: CGFloat = 10
                    
                    DraggableCircle(position: $points[index], frame: proxy.size,  color: .blue)
                        .offset(x: vertex.x * proxy.size.width, y: vertex.y * proxy.size.height)
                }
            }
        }
    }
}

#Preview {
    //DraggableBezierCurveGridView()
}
