//
//  FileRenderer.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import AVFoundation
import Cocoa

struct FileRenderer {
    //
    struct Spec {
        let fileType: AVFileType
        let codec: AVVideoCodecType
        let size: CGSize
        let duration: Double
        let frameRate: Double
    }
    
    ///
    static func renderVideo<E: Editor>(for editor: E, to url: URL, with spec: Spec, completion: @escaping (Bool) -> Void = { _ in }) {
        let videoWriter = try! AVAssetWriter(outputURL: url, fileType: spec.fileType)
        
        // Video settings
        let settings: [String: Any] = [
            AVVideoCodecKey: spec.codec,
            AVVideoWidthKey: spec.size.width,
            AVVideoHeightKey: spec.size.height
        ]
        
        let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        let pixelBufferAdaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: writerInput, sourcePixelBufferAttributes: nil)
        
        videoWriter.add(writerInput)
        videoWriter.startWriting()
        videoWriter.startSession(atSourceTime: .zero)
        
        let frameDuration = 1 / spec.frameRate
        let numFrames = Int(spec.duration * spec.frameRate)
        var frameCount = 0
        
        writerInput.requestMediaDataWhenReady(on: .global()) {
            //
            while writerInput.isReadyForMoreMediaData && frameCount < numFrames {
                autoreleasepool {
                    let time = Double(frameCount) * frameDuration
                    if let pixelBuffer = toPixelBuffer(editor: editor, size: spec.size, t: time) {
                        let presentationTime: CMTime = .init(value: Int64(frameCount), timescale: Int32(spec.frameRate))
                        pixelBufferAdaptor.append(pixelBuffer, withPresentationTime: presentationTime)
                    }
                    frameCount += 1
                }
            }
            
            if frameCount >= numFrames {
                writerInput.markAsFinished()
                videoWriter.finishWriting {
                    // Error.
                    if let error = videoWriter.error {
                        print(error.localizedDescription)
                    }
                    completion(videoWriter.status == .completed)
                }
            }
        }
    }
}

// MARK: - File Type
enum FileType: Int, CaseIterable, Identifiable, CustomStringConvertible {
    //
    case mp4 = 0, mov
    
    var id: Int {
        self.rawValue
    }
    
    var description: String {
        switch self {
        case .mp4:
            "MP4"
        case .mov:
            "MOV"
        }
    }
    
    var avFileType: AVFileType {
        switch self {
        case .mp4:
            AVFileType.mp4
        case .mov:
            AVFileType.mov
        }
    }
    
    var allowedCodecs: [Codec] {
        switch self {
        case .mp4:
            [.h264, .hevc]
        case .mov:
            [.h264, .hevc, .proRes422Proxy, .proRes422LT, .proRes422, .proRes422HQ]
        }
    }
    
    var fileExtension: String {
        switch self {
        case .mp4:
            "mp4"
        case .mov:
            "mov"
        }
    }
    
    var utType: UTType {
        switch self {
        case .mp4:
            UTType.mpeg4Movie
        case .mov:
            UTType.quickTimeMovie
        }
    }
}

// MARK: - Codec
enum Codec: Int, CaseIterable, Identifiable, CustomStringConvertible {
    //
    case h264 = 0, hevc, proRes422Proxy, proRes422LT, proRes422, proRes422HQ
    
    var id: Int {
        self.rawValue
    }
    
    var description: String {
        switch self {
        case .h264:
            "H.264"
        case .hevc:
            "HEVC (H.265)"
        case .proRes422Proxy:
            "ProRes 422 Proxy"
        case .proRes422LT:
            "ProRes 422 LT"
        case .proRes422:
            "ProRes 422"
        case .proRes422HQ:
            "ProRes 422 HQ"
        }
    }
    
    var avVideoCodecType: AVVideoCodecType {
        switch self {
        case .h264:
            AVVideoCodecType.h264
        case .hevc:
            AVVideoCodecType.hevc
        case .proRes422Proxy:
            AVVideoCodecType.proRes422Proxy
        case .proRes422LT:
            AVVideoCodecType.proRes422LT
        case .proRes422:
            AVVideoCodecType.proRes422
        case .proRes422HQ:
            AVVideoCodecType.proRes422HQ
        }
    }
}

// MARK: - Frame Rate
enum FrameRate: Double, CaseIterable, Identifiable, CustomStringConvertible {
    //
    case _24 = 24, _30 = 30, _60 = 60
    
    var id: Double {
        self.rawValue
    }
    
    var description: String {
        switch self {
        case ._24:
            "24"
        case ._30:
            "30"
        case ._60:
            "60"
        }
    }
    
    //
    var value: Double {
        self.rawValue
    }
}

