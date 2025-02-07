//
//  Overlays.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/6/25.
//

import CoreGraphics
import Observation

@Observable
class BezierGrid {
    //
    var show: Bool = false
    var rows: Int
    var cols: Int
    var grid: [BezierVertex]
    
    init(rows: Int, cols: Int) {
        self.rows = rows
        self.cols = cols
        self.grid = Self.makeGrid(rows: rows, cols: cols)
    }
    
    func index(row: Int, col: Int) -> Int {
        return row * cols + col
    }
    
    static func makeGrid(rows: Int, cols: Int) -> [BezierVertex] {
        var vertices: [BezierVertex] = []
        for row in 0..<rows {
            for col in 0..<cols {
                // All positions normalized.
                let spacingX = 1 / (3 * CGFloat(cols - 1))
                let spacingY = 1 / (3 * CGFloat(rows - 1))
                let position = CGPoint(x: CGFloat(col) / CGFloat(cols - 1), y: CGFloat(row) / CGFloat(rows - 1))
                
                vertices.append(.init(
                    position: position,
                    leadingControlPoint: CGPoint(x: position.x - spacingX, y: position.y),
                    topControlPoint: CGPoint(x: position.x, y: position.y - spacingY),
                    trailingControlPoint: CGPoint(x: position.x + spacingX, y: position.y),
                    bottomControlPoint: CGPoint(x: position.x, y: position.y + spacingY)
                ))
            }
        }
        return vertices
    }
    
    // TODO: -
    func updateGrid(rows newRows: Int, cols newCols: Int) {
        grid = Self.makeGrid(rows: newRows, cols: newCols)
        rows = newRows
        cols = newCols
    }
}

// MARK: - Bezier Vertex

struct BezierVertex {
    
    enum ControlPoint {
        case leading, top, trailing, bottom
    }
    
    var position: CGPoint
    var leadingControlPoint: CGPoint
    var topControlPoint: CGPoint
    var trailingControlPoint: CGPoint
    var bottomControlPoint: CGPoint
    
    init(position: CGPoint, leadingControlPoint: CGPoint, topControlPoint: CGPoint, trailingControlPoint: CGPoint, bottomControlPoint: CGPoint) {
        self.position = position
        self.leadingControlPoint = leadingControlPoint
        self.topControlPoint = topControlPoint
        self.trailingControlPoint = trailingControlPoint
        self.bottomControlPoint = bottomControlPoint
    }
    
    mutating func moveVertex(dx: CGFloat, dy: CGFloat) {
        let translation: CGPoint = .init(x: dx, y: dy)
        position += translation
        leadingControlPoint += translation
        topControlPoint += translation
        trailingControlPoint += translation
        bottomControlPoint += translation
    }
    
    mutating func moveControlPoint(_ controlPoint: ControlPoint, dx: CGFloat, dy: CGFloat) {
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
