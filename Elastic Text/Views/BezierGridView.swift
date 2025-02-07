//
//  BezierGridView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/4/25.
//

import Combine
import SwiftUI

struct BezierGridView: View {
    //
    @Bindable var bezierGrid: BezierGrid
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Canvas { context, size in
                    //let _ = updateTrigger
                    for col in 0..<bezierGrid.cols {
                        for row in 0..<bezierGrid.rows {
                            // Get index.
                            let idx = bezierGrid.index(row: row, col: col)
                            
                            // Horizontal
                            if col < bezierGrid.cols - 1 {
                                let curr = bezierGrid.grid[idx]
                                let next = bezierGrid.grid[idx + 1]
                                let path = Path { path in
                                    path.move(to: curr.position.fromUnit(to: size))
                                    path.addCurve(to: next.position.fromUnit(to: size),
                                                  control1: curr.trailingControlPoint.fromUnit(to: size),
                                                  control2: next.leadingControlPoint.fromUnit(to: size))
                                }
                                context.stroke(path, with: .color(.black), style: .init(lineWidth: 1))
                            }
                            
                            // Vertical
                            if row < bezierGrid.rows - 1 {
                                let curr = bezierGrid.grid[idx]
                                let next = bezierGrid.grid[idx + bezierGrid.cols]
                                let path = Path { path in
                                    path.move(to: curr.position.fromUnit(to: size))
                                    path.addCurve(to: next.position.fromUnit(to: size),
                                                  control1: curr.bottomControlPoint.fromUnit(to: size),
                                                  control2: next.topControlPoint.fromUnit(to: size))
                                }
                                context.stroke(path, with: .color(.black), style: .init(lineWidth: 1))
                            }
                            
                            // Lines to control points
                            let vertex = bezierGrid.grid[idx]
                            let path = Path { path in
                                path.move(to: vertex.position.fromUnit(to: size))
                                path.addLine(to: vertex.leadingControlPoint.fromUnit(to: size))
                                path.move(to: vertex.position.fromUnit(to: size))
                                path.addLine(to: vertex.topControlPoint.fromUnit(to: size))
                                path.move(to: vertex.position.fromUnit(to: size))
                                path.addLine(to: vertex.bottomControlPoint.fromUnit(to: size))
                                path.move(to: vertex.position.fromUnit(to: size))
                                path.addLine(to: vertex.trailingControlPoint.fromUnit(to: size))
                            }
                            context.stroke(path, with: .color(.black), style: .init(lineWidth: 1, dash: [8, 4]))
                        }
                    }
                }
                ForEach(0..<bezierGrid.rows, id: \.self) { row in
                    ForEach(0..<bezierGrid.cols, id: \.self) { col in
                        let idx = bezierGrid.index(row: row, col: col)
                        if idx < bezierGrid.grid.count {
                            DraggableBezierVertex($bezierGrid.grid[idx], in: proxy.size)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(.rect)
    }
}

struct DraggableBezierVertex: View {
    @Binding var vertex: BezierVertex
    let parentSize: CGSize
    
    //
    private let circleSize: CGFloat = 12
    @State private var translation: CGSize = .zero
    
    init(_ vertex: Binding<BezierVertex>, in parentSize: CGSize) {
        self._vertex = vertex
        self.parentSize = parentSize
    }

    var body: some View {
        ZStack {
            // Control points
            ControlPointView(vertex.leadingControlPoint, in: parentSize) { dx, dy in
                vertex.moveControlPoint(.leading, dx: dx, dy: dy)
            }
            ControlPointView(vertex.topControlPoint, in: parentSize) { dx, dy in
                vertex.moveControlPoint(.top, dx: dx, dy: dy)
            }
            ControlPointView(vertex.trailingControlPoint, in: parentSize) { dx, dy in
                vertex.moveControlPoint(.trailing, dx: dx, dy: dy)
            }
            ControlPointView(vertex.bottomControlPoint, in: parentSize) { dx, dy in
                vertex.moveControlPoint(.bottom, dx: dx, dy: dy)
            }

            // Main vertex
            SwiftUI.Circle()
                .fill(Color.blue)
                .frame(width: circleSize, height: circleSize)
                .position(vertex.position.fromUnit(to: parentSize))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            // Normalize
                            let dx = (value.translation.width - translation.width) / parentSize.width
                            let dy = (value.translation.height - translation.height) / parentSize.height
                            
                            vertex.moveVertex(dx: dx, dy: dy)
                            
                            translation = value.translation
                        }
                        .onEnded { value in
                            translation = .zero
                        }
                )
        }
    }
}

struct ControlPointView: View {
    var position: CGPoint
    let parentSize: CGSize
    let onDragged: (CGFloat, CGFloat) -> Void
    
    //
    private let circleSize: CGFloat = 6
    @State private var translation: CGSize = .zero
    
    init(_ position: CGPoint, in parentSize: CGSize, onDragged: @escaping (CGFloat, CGFloat) -> Void) {
        self.position = position
        self.parentSize = parentSize
        self.onDragged = onDragged
    }

    var body: some View {
        SwiftUI.Circle()
            .fill(Color.red)
            .frame(width: circleSize, height: circleSize)
            .position(position.fromUnit(to: parentSize))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        // Normalize
                        let dx = (value.translation.width - translation.width) / parentSize.width
                        let dy = (value.translation.height - translation.height) / parentSize.height
                        
                        onDragged(dx, dy)
                        
                        translation = value.translation
                    }
                    .onEnded { value in
                        translation = .zero
                    }
            )
    }
}
