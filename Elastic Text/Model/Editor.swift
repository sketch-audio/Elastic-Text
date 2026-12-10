//
//  Editor.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import AVFoundation
import CoreGraphics
import CoreText

protocol Editor: AnyObject {
    var name: String { get }
    var params: AllParameters { get }
    var bezierGrid: BezierGrid? { get }
    func render(context: CGContext, size: CGSize, t: CGFloat)
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont
}

extension Editor {
    var bezierGrid: BezierGrid? {
        nil
    }
}

// MARK: - Editor Types
enum EditorType: Int, CaseIterable, Identifiable {
    case centerText, cube, circle, xyz, squishy, replicate, funHouse, quilt, googleFonts
    
    var name: String {
        switch self {
        case .centerText:
            "Center Text"
        case .cube:
            "Cube"
        case .circle:
            "Circle"
        case .xyz:
            "XYZ"
        case .squishy:
            "Squishy"
        case .replicate:
            "Replicate"
        case .funHouse:
            "Fun House"
        case .quilt:
            "Quilt"
        case .googleFonts:
            "Google Fonts"
        }
    }
    
    var id: Int {
        rawValue
    }
}

// MARK: - AnyEditor
class AnyEditor: Editor {
    //
    var name: String
    var params: AllParameters
    var bezierGrid: BezierGrid?
    var _render: (CGContext, CGSize, CGFloat) -> Void
    var _resolveFont: (GlyphPosition, CGFloat) -> CTFont
    
    init<E: Editor>(_ editor: E) {
        name = editor.name
        params = editor.params
        bezierGrid = editor.bezierGrid
        _render = editor.render
        _resolveFont = editor.resolveFont
    }
    
    func render(context: CGContext, size: CGSize, t: CGFloat) {
        _render(context, size, t)
    }
    
    func resolveFont(for position: GlyphPosition, t: CGFloat) -> CTFont {
        _resolveFont(position, t)
    }
}

// MARK: - Pixel Buffer
func toPixelBuffer<E: Editor>(editor: E, size: CGSize, t: CGFloat) -> CVPixelBuffer? {
    guard let pixelBuffer: CVPixelBuffer = .create(size: size) else { return nil }
    
    CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
    defer {
        CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly)
    }
    
    guard let baseAddress = CVPixelBufferGetBaseAddress(pixelBuffer) else {
        print("Failed to get base address of the pixel buffer.")
        return nil
    }
    
    let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.noneSkipFirst.rawValue
    
    guard let context = CGContext(
        data: baseAddress,
        width: Int(size.width),
        height: Int(size.height),
        bitsPerComponent: 8,
        bytesPerRow: bytesPerRow,
        space: colorSpace,
        bitmapInfo: bitmapInfo
    ) else {
        print("Failed to create CGContext.")
        return nil
    }
    
    // Does this really improve quality?
    context.setAllowsAntialiasing(true)
    context.setShouldAntialias(true)
    
    context.translateBy(x: 0, y: size.height) // Move the origin to the top-left corner
    context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
    
    // Call the provided rendering function
    editor.render(context: context, size: size, t: t)
    
    return pixelBuffer
}
