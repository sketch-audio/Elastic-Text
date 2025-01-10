//
//  CanvasView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

struct CanvasView<E: Editor>: View {
    
    let editor: E
    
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
                        editor.render(context: cgContext, size: size, t: t, scale: resolvePreviewScale())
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
                                editor: editor,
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
            timer = .init(timeInterval: 0.01, repeats: true, block: { _ in
                if playing {
                    t += 0.01
                }
            })
            RunLoop.main.add(timer!, forMode: .common) // So we can keep animating during control interaction.
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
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
}

#Preview {
    CanvasView(editor: Hello())
}
