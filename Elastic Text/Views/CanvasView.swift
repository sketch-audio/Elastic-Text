//
//  CanvasView.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI
import Observation

struct CanvasView<E: Editor>: View {
    
    let editor: E
    
    @State private var driver: AnimationDriver = .init()
    @State private var canvasSize: CanvasSize = .reel
    @State private var previewWidth: CGFloat = 0
    
    // Export
    @State private var fileType: FileType = .mp4
    @State private var codec: Codec = .hevc
    @State private var frameRate: FrameRate = ._60
    @State private var duration: Int = 10
    
    //
    @State private var showGrid: Bool = false
    
    var body: some View {
        ZStack {
            VStack {
                Canvas { context, size in
                    context.withCGContext { cgContext in
                        let scale = resolvePreviewScale()
                        cgContext.scaleBy(x: scale, y: scale)
                        editor.render(context: cgContext, size: canvasSize.size, t: driver.t)
                    }
                }
                .aspectRatio(canvasSize.aspectRatio, contentMode: .fit)
                .readingAxis(.width, with: $previewWidth)
                .overlay {
                    if let bezierGrid = editor.bezierGrid, bezierGrid.show {
                        BezierGridView(bezierGrid: bezierGrid)
                    }
                }
                
                // MARK: - Bezier Grid?
                if let bezierGrid = editor.bezierGrid {
                    HStack {
                        Button {
                            bezierGrid.show.toggle()
                        } label: {
                            Label("Show", systemImage: "grid")
                        }
                        
                        //
                        Text("Rows")
                        Button {
                            let rows = bezierGrid.rows
                            let cols = bezierGrid.cols
                            if rows < 10 {
                                bezierGrid.updateGrid(rows: rows + 1, cols: cols)
                            }
                        } label: {
                            Label("Add", systemImage: "plus")
                        }
                        
                        Button {
                            let rows = bezierGrid.rows
                            let cols = bezierGrid.cols
                            if rows > 3 {
                                bezierGrid.updateGrid(rows: rows - 1, cols: cols)
                            }
                        } label: {
                            Label("Remove", systemImage: "minus")
                        }
                        
                        //
                        Text("Cols")
                        Button {
                            let rows = bezierGrid.rows
                            let cols = bezierGrid.cols
                            if cols < 10 {
                                bezierGrid.updateGrid(rows: rows, cols: cols + 1)
                            }
                        } label: {
                            Label("Add", systemImage: "plus")
                        }
                        
                        Button {
                            let rows = bezierGrid.rows
                            let cols = bezierGrid.cols
                            if cols > 3 {
                                bezierGrid.updateGrid(rows: rows, cols: cols - 1)
                            }
                        } label: {
                            Label("Remove", systemImage: "minus")
                        }
                    }
                }
                
                // MARK: - Transport
                HStack {
                    Button {
                        driver.togglePlaying()
                    } label: {
                        (driver.playing ? Label("Stop", systemImage: "stop") : Label("Play", systemImage: "play"))
                    }
                    
                    Button {
                        driver.reset()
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
                HStack {
                    Picker("File Type", selection: $fileType) {
                        ForEach(FileType.allCases) {
                            Text($0.description)
                                .tag($0)
                        }
                    }
                    Picker("Codec", selection: $codec) {
                        ForEach(fileType.allowedCodecs) {
                            Text($0.description)
                                .tag($0)
                        }
                    }
                    HStack {
                        Text("Duration")
                        Slider(value: .convert($duration), in: 1...30)
                        Text("\(duration) s")
                    }
                    Picker("Frame Rate", selection: $frameRate) {
                        ForEach(FrameRate.allCases) {
                            Text($0.description)
                                .tag($0)
                        }
                    }
                    Button {
                        //
                        let spec: FileRenderer.Spec = .init(
                            fileType: fileType.avFileType,
                            codec: codec.avVideoCodecType,
                            size: canvasSize.size,
                            duration: Double(duration),
                            frameRate: frameRate.value
                        )
                        
                        showSavePanel { url in
                            if let url {
                               FileRenderer.renderVideo(for: editor, to: url, with: spec)
                            }
                        }
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .onAppear {
            driver.setup()
        }
        .onDisappear {
            driver.tearDown()
        }
        .onChange(of: fileType) {
            // Make sure we have a compatible codec, if switching away from .mov, for example.
            if !fileType.allowedCodecs.contains(codec) {
                codec = .hevc
            }
        }
    }
    
    // MARK: - Private
    private func resolvePreviewScale() -> CGFloat {
        return previewWidth / canvasSize.size.width
    }
    
    private func showSavePanel(completion: @escaping (URL?) -> Void) {
#if os(macOS)
        let savePanel = NSSavePanel()
        
        savePanel.title = "Export File"
        savePanel.allowedContentTypes = [fileType.utType]
        savePanel.canCreateDirectories = true
        savePanel.isExtensionHidden = true
        savePanel.allowsOtherFileTypes = false
        savePanel.nameFieldLabel = "File Name:"
        savePanel.nameFieldStringValue = "output"
        
        savePanel.begin { response in
            if response == .OK {
                completion(savePanel.url)
            } else {
                completion(nil)
            }
        }
#endif
    }
}

// MARK: - AnimationDriver

@Observable
fileprivate class AnimationDriver {
    
    private(set) var playing: Bool = true
    private(set) var t: CGFloat = 0
    
    private var timer: Timer? = nil
    private let dt: CGFloat = 0.01

    func togglePlaying() {
        playing.toggle()
    }
    
    func reset() {
        t = 0
    }
    
    func increment() {
        if playing {
            t += dt
        }
    }
    
    func setup() {
        //
        if timer != nil {
            tearDown()
        }
        
        timer = .init(timeInterval: dt, repeats: true, block: { [weak self] _ in
            guard let self else { return }
            increment()
        })
        RunLoop.main.add(timer!, forMode: .common) // So we can keep animating during control interaction.
    }
    
    func tearDown() {
        timer?.invalidate()
        timer = nil
    }
}


#Preview {
    CanvasView(editor: CenterText())
}
