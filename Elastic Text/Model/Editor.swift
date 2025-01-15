//
//  Editor.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/10/25.
//

import Cocoa

protocol Editor {
    var name: String { get }
    var allParameters: AllParameters { get }
    func render(context: CGContext, size: CGSize, t: CGFloat, scale: CGFloat)
}

// MARK: - Editor Types
enum EditorType: Int, CaseIterable, Identifiable {
    case hello = 0, cube, circle, xyz
    
    var name: String {
        switch self {
        case .hello:
            "Hello"
        case .cube:
            "Cube"
        case .circle:
            "Circle"
        case .xyz:
            "XYZ"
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
    var allParameters: AllParameters
    var _render: (CGContext, CGSize, CGFloat, CGFloat) -> Void
    
    init<E: Editor>(_ editor: E) {
        name = editor.name
        allParameters = editor.allParameters
        _render = editor.render
    }
    
    func render(context: CGContext, size: CGSize, t: CGFloat, scale: CGFloat) {
        _render(context, size, t, scale)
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
    editor.render(context: context, size: size, t: t, scale: 1)
    
    return pixelBuffer
}
