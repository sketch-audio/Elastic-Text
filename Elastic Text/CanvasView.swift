//
//  CanvasView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

struct CanvasView: View {
    
    @State private var timer: Timer?
    @State private var t: CGFloat = 0
    @State private var playing: Bool = true
    
    @State private var canvasSize: CanvasSize = .reel
    @State private var previewWidth: CGFloat = 0
    
    var body: some View {
        ZStack {
            VStack {
                Canvas { context, size in
                    context.withCGContext { cgContext in
                        Self.render(context: cgContext, size: size, t: t, scale: resolvePreviewScale())
                    }
                }
                .aspectRatio(canvasSize.aspectRatio, contentMode: .fit)
                .readingAxis(.width, with: $previewWidth)
                
                // MARK: - Transport
                HStack {
                    Button {
                        playing.toggle()
                    } label: {
                        (playing ? Label("Stop", systemImage: "stop") : Label("Play", systemImage: "play"))
                    }
                    
                    Button {
                        t = 0
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                    }
                }
                
                // MARK: - Canvas Sizes
                HStack {
                    ForEach(CanvasSize.allCases) { size in
                        Button {
                            canvasSize = size
                        } label: {
                            Text(size.description)
                        }
                    }
                }
                
                // MARK: - Export
                Button {
                    let size = canvasSize.size
                    let duration = 5.0 // seconds
                    let frameRate = 30 // FPS
                    
                    showSavePanel { url in
                        if let url {
                            FileRenderer.renderVideo(
                                outputURL: url,
                                size: size,
                                duration: duration,
                                frameRate: frameRate
                            ) { success in
                                if success {
                                    print("Video successfully rendered to \(url)")
                                } else {
                                    print("Failed to render video.")
                                }
                            }
                        } else {
                            print("User canceled file save.")
                        }
                    }
                } label: {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
            }
        }
        .onAppear {
            timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
                if playing {
                    t += 0.01
                }
            }
        }
    }
    
    // MARK: - Private
    private func resolvePreviewScale() -> CGFloat {
        return previewWidth / canvasSize.size.width
    }
    
    private func showSavePanel(completion: @escaping (URL?) -> Void) {
        let savePanel = NSSavePanel()
        savePanel.title = "Choose File Save Location"
        savePanel.allowedContentTypes = [.mpeg4Movie]
        savePanel.canCreateDirectories = true
        savePanel.nameFieldStringValue = "output.mp4" // Default file name

        savePanel.begin { response in
            if response == .OK {
                completion(savePanel.url) // The selected file URL
            } else {
                completion(nil) // User canceled the operation
            }
        }
    }
    
    // MARK: - Render
    public static func render(context: CGContext, size: CGSize, t: CGFloat, scale: CGFloat = 1) {
        //
        context.scaleBy(x: scale, y: scale)
        let width = size.width / scale
        let height = size.height / scale
        
        let bg: CGRect = .init(x: 0, y: 0, width: width, height: height)
        context.setFillColor(.white)
        context.fill([bg])
        
        func rect(size: CGFloat, color: NSColor) {
            context.translateBy(x: width / 2, y: height / 2)
            let r: CGFloat = size
            let rect: CGRect = .init(x: -r, y: -r, width: 2 * r, height: 2 * r)
            var tx: CGAffineTransform = .init(rotationAngle: sin(t))
            
            context.setFillColor(color.cgColor)
            context.addPath(.init(rect: rect, transform: &tx))
            context.fillPath()
            context.translateBy(x: -width / 2, y: -height / 2)
        }
        
        rect(size: 200, color: .black)
        
        // Create an NSAttributedString with the specified attributes
        let attributedString = NSAttributedString(
            string: "Hello, world.",
            attributes: [
                .foregroundColor: NSColor.red,
                .font: NSFont(name: "SF Pro", size: 100)!
            ]
        )
        
        // Create a CTLine from the attributed string
        let line = CTLineCreateWithAttributedString(attributedString)
        
        // Get typographic bounds
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        var leading: CGFloat = 0
        CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        
        let textSize = attributedString.size()
        
        context.translateBy(x: width / 2, y: height / 2)
        let rect: CGRect = .init(x: -textSize.width/2, y: -textSize.height/2, width: textSize.width, height: textSize.height)
        var tx: CGAffineTransform = .identity
        
        context.setFillColor(NSColor.blue.cgColor)
        context.addPath(.init(rect: rect, transform: &tx))
        context.fillPath()
        context.translateBy(x: -width / 2, y: -height / 2)
        
        // Save the current graphics state
        context.saveGState()
        
        context.translateBy(x: 0, y: height) // Move the origin to the top-left corner
        context.scaleBy(x: 1.0, y: -1.0)    // Flip the y-axis
        context.textPosition = .init(x: (width - textSize.width) / 2, y: (height - textSize.height) / 2 + descent)
        CTLineDraw(line, context)
        
        // Restore the graphics state
        context.restoreGState()
    }
    
    // MARK: - Pixel Buffer
    public static func toPixelBuffer(size: CGSize, t: CGFloat) -> CVPixelBuffer? {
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
        Self.render(context: context, size: size, t: t)
        
        return pixelBuffer
    }
}

#Preview {
    CanvasView()
}
