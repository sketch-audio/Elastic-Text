//
//  NSImage+PixelBuffer.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import AVFoundation

extension CVPixelBuffer {
    ///
    static func create(size: CGSize) -> CVPixelBuffer? {
        //
        let attrs = [
            kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue,
            kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue
        ] as CFDictionary
        
        var pixelBuffer: CVPixelBuffer?
        let _ = CVPixelBufferCreate(kCFAllocatorDefault,
                                    Int(size.width),
                                    Int(size.height),
                                    kCVPixelFormatType_32ARGB,
                                    attrs,
                                    &pixelBuffer)
        
        return pixelBuffer
    }
}
