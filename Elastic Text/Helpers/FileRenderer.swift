//
//  FileRenderer.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import AVFoundation
import Cocoa

struct FileRenderer {
    ///
    static func renderVideo<E: Editor>(editor: E, outputURL: URL, size: CGSize, duration: TimeInterval, frameRate: Int, completion: @escaping (Bool) -> Void) {
        let videoWriter = try! AVAssetWriter(outputURL: outputURL, fileType: .mov)
        
        // Video settings
        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.proRes422,
            AVVideoWidthKey: size.width,
            AVVideoHeightKey: size.height
        ]
        let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        let pixelBufferAdaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: writerInput, sourcePixelBufferAttributes: nil)
        
        videoWriter.add(writerInput)
        videoWriter.startWriting()
        videoWriter.startSession(atSourceTime: .zero)
        
        let frameDuration = 1.0 / Double(frameRate)
        let numFrames = Int(duration * Double(frameRate))
        var frameCount = 0
        
        writerInput.requestMediaDataWhenReady(on: .global()) {
            //
            while writerInput.isReadyForMoreMediaData && frameCount < numFrames {
                autoreleasepool {
                    let time = Double(frameCount) * frameDuration
                    if let pixelBuffer = toPixelBuffer(editor: editor, size: size, t: time) {
                        let presentationTime = CMTime(value: Int64(frameCount), timescale: Int32(frameRate))
                        pixelBufferAdaptor.append(pixelBuffer, withPresentationTime: presentationTime)
                    }
                    frameCount += 1
                }
            }
            
            if frameCount >= numFrames {
                writerInput.markAsFinished()
                videoWriter.finishWriting {
                    if let error = videoWriter.error {
                        print(error.localizedDescription)
                    }
                    completion(videoWriter.status == .completed)
                }
            }
        }
    }
}

