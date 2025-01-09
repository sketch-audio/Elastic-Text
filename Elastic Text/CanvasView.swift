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
    @State private var playing: Bool = false
    
    @State private var canvasSize: CanvasSize = .reel
    @State private var previewWidth: CGFloat = 0
    
    var body: some View {
        ZStack {
            VStack {
                Canvas { context, size in
                    let bg: CGRect = .init(x: 0, y: 0, width: size.width, height: size.height)
                    context.fill(.init(bg), with: .color(.white))
                    
                    context.translateBy(x: size.width / 2, y: size.height / 2)
                    
                    let k = resolvePreviewScale()
                    let r: CGFloat = k * 200
                    let rect: CGRect = .init(x: -r, y: -r, width: 2 * r, height: 2 * r)
                    let t: CGAffineTransform = .init(rotationAngle: sin(t))
                    context.fill(.init(rect).applying(t), with: .color(.black))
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
}

#Preview {
    CanvasView()
}
