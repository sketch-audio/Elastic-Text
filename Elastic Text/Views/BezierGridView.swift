//
//  BezierGridView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/4/25.
//

import Combine
import SwiftUI

struct BezierGridView: View {
    var vertices: [[BezierVertex]]
    
    @State private var updateTrigger = 0 // Simple trigger to refresh the view
    @State private var cancellables = Set<AnyCancellable>()

    var rows: Int {
        vertices.count //
    }
    
    var cols: Int {
        vertices[0].count //
    }

//    init(rows: Int, cols: Int) {
//        self.rows = rows
//        self.cols = cols
//        _vertices = State(initialValue: Self.createGrid(rows: rows, cols: cols))
//    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Canvas { context, size in
                    let _ = updateTrigger
                    for col in 0..<cols {
                        for row in 0..<rows {
                            // Horizontal
                            if col < cols - 1 {
                                let curr = vertices[row][col]
                                let next = vertices[row][col + 1]
                                let path = Path { path in
                                    path.move(to: curr.position.fromUnit(to: size))
                                    path.addCurve(to: next.position.fromUnit(to: size),
                                                  control1: curr.trailingControlPoint.fromUnit(to: size),
                                                  control2: next.leadingControlPoint.fromUnit(to: size))
                                }
                                context.stroke(path, with: .color(.black), style: .init(lineWidth: 1))
                            }
                            
                            // Vertical
                            if row < rows - 1 {
                                let curr = vertices[row][col]
                                let next = vertices[row + 1][col]
                                let path = Path { path in
                                    path.move(to: curr.position.fromUnit(to: size))
                                    path.addCurve(to: next.position.fromUnit(to: size),
                                                  control1: curr.bottomControlPoint.fromUnit(to: size),
                                                  control2: next.topControlPoint.fromUnit(to: size))
                                }
                                context.stroke(path, with: .color(.black), style: .init(lineWidth: 1))
                            }
                            
                            // Lines to control points
                            let vertex = vertices[row][col]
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
                ForEach(0..<rows, id: \.self) { row in
                    ForEach(0..<cols, id: \.self) { col in
                        DraggableBezierVertex(vertices[row][col], in: proxy.size)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        //.background(.white)
        .onAppear {
            subscribeToVertexChanges()
        }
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
    
    private func subscribeToVertexChanges() {
            for row in vertices {
                for vertex in row {
                    vertex.objectWillChange
                        .sink { _ in
                            DispatchQueue.main.async {
                                updateTrigger += 1 // Triggers a re-render
                            }
                        }
                        .store(in: &cancellables)
                }
            }
        }
}

struct DraggableBezierVertex: View {
    @ObservedObject var vertex: BezierVertex
    let parentSize: CGSize
    
    //
    private let circleSize: CGFloat = 12
    @State private var translation: CGSize = .zero
    
    init(_ vertex: BezierVertex, in parentSize: CGSize) {
        self.vertex = vertex
        self.parentSize = parentSize
    }

    var body: some View {
        ZStack {
            // Control points
            ControlPointView($vertex.leadingControlPoint, in: parentSize) { dx, dy in
                vertex.moveControlPoint(.leading, dx: dx, dy: dy)
            }
            ControlPointView($vertex.topControlPoint, in: parentSize) { dx, dy in
                vertex.moveControlPoint(.top, dx: dx, dy: dy)
            }
            ControlPointView($vertex.trailingControlPoint, in: parentSize) { dx, dy in
                vertex.moveControlPoint(.trailing, dx: dx, dy: dy)
            }
            ControlPointView($vertex.bottomControlPoint, in: parentSize) { dx, dy in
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
    @Binding var position: CGPoint
    let parentSize: CGSize
    let onDragged: (CGFloat, CGFloat) -> Void
    
    //
    private let circleSize: CGFloat = 6
    @State private var translation: CGSize = .zero
    
    init(_ position: Binding<CGPoint>, in parentSize: CGSize, onDragged: @escaping (CGFloat, CGFloat) -> Void) {
        self._position = position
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

//
class BezierVertex: ObservableObject {
    
    enum ControlPoint {
        case leading, top, trailing, bottom
    }
    
    @Published var position: CGPoint
    @Published var leadingControlPoint: CGPoint
    @Published var topControlPoint: CGPoint
    @Published var trailingControlPoint: CGPoint
    @Published var bottomControlPoint: CGPoint
    
    init(position: CGPoint, leadingControlPoint: CGPoint, topControlPoint: CGPoint, trailingControlPoint: CGPoint, bottomControlPoint: CGPoint) {
        self.position = position
        self.leadingControlPoint = leadingControlPoint
        self.topControlPoint = topControlPoint
        self.trailingControlPoint = trailingControlPoint
        self.bottomControlPoint = bottomControlPoint
    }
    
    func moveVertex(dx: CGFloat, dy: CGFloat) {
        let translation: CGPoint = .init(x: dx, y: dy)
        position += translation
        leadingControlPoint += translation
        topControlPoint += translation
        trailingControlPoint += translation
        bottomControlPoint += translation
    }
    
    func moveControlPoint(_ controlPoint: ControlPoint, dx: CGFloat, dy: CGFloat) {
        let translation: CGPoint = .init(x: dx, y: dy)
        switch controlPoint {
        case .leading:
            let pos = leadingControlPoint + translation
            let r = position.distance(to: trailingControlPoint)
            let theta = position.angle(to: pos) + .pi
            leadingControlPoint = pos
            trailingControlPoint = .init(r: r, theta: theta, relativeTo: position)
        case .top:
            let pos = topControlPoint + translation
            let r = position.distance(to: bottomControlPoint)
            let theta = position.angle(to: pos) + .pi
            topControlPoint = pos
            bottomControlPoint = .init(r: r, theta: theta, relativeTo: position)
        case .trailing:
            let pos = trailingControlPoint + translation
            let r: CGFloat = position.distance(to: leadingControlPoint)
            let theta = position.angle(to: pos) + .pi
            trailingControlPoint = pos
            leadingControlPoint = .init(r: r, theta: theta, relativeTo: position)
        case .bottom:
            let pos = bottomControlPoint + translation
            let r = position.distance(to: topControlPoint)
            let theta = position.angle(to: pos) + .pi
            bottomControlPoint = pos
            topControlPoint = .init(r: r, theta: theta, relativeTo: position)
        }
    }
}

//#Preview {
//    BezierGridView(rows: 4, cols: 5)
//}
