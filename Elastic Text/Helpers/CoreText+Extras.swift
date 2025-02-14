//
//  CoreText+Extras.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/13/25.
//

import CoreText
import Foundation

///
struct TypographicBounds {
    let width: CGFloat
    let ascent: CGFloat
    let descent: CGFloat
    let leading: CGFloat
}

///
struct GlyphPosition {
    let char: Int
    let line: Int
}

///
typealias FontResolver = (_ position: GlyphPosition, _ t: CGFloat) -> CTFont

// MARK: - CTRun

extension CTRun {
    var glyphCount: Int {
        return CTRunGetGlyphCount(self)
    }
}

// MARK: - CTLine

extension CTLine {
    
    static func create(with attributedString: NSAttributedString) -> CTLine {
        return CTLineCreateWithAttributedString(attributedString)
    }
    
    var glyphCount: Int {
        return CTLineGetGlyphCount(self)
    }
    
    var runs: [CTRun] {
        return CTLineGetGlyphRuns(self) as? [CTRun] ?? []
    }
    
    var positions: [CGPoint] {
        return runs.flatMap { run in
            var runPositions: [CGPoint] = .init(repeating: .zero, count: run.glyphCount)
            CTRunGetPositions(run, .init(location: 0, length: run.glyphCount), &runPositions)
            return runPositions
        }
    }
    
    var cgGlyphs: [CGGlyph] {
        return runs.flatMap { run in
            var runGlyphs: [CGGlyph] = .init(repeating: 0, count: run.glyphCount)
            CTRunGetGlyphs(run, .init(location: 0, length: run.glyphCount), &runGlyphs)
            return runGlyphs
        }
    }
    
    var ascent: CGFloat {
        var _ascent: CGFloat = 0
        CTLineGetTypographicBounds(self, &_ascent, nil, nil)
        return _ascent
    }
    
    var descent: CGFloat {
        var _descent: CGFloat = 0
        CTLineGetTypographicBounds(self, nil, &_descent, nil)
        return _descent
    }
    
    var leading: CGFloat {
        var _leading: CGFloat = 0
        CTLineGetTypographicBounds(self, nil, nil, &_leading)
        return _leading
    }
    
    var width: CGFloat {
        return CTLineGetTypographicBounds(self, nil, nil, nil)
    }
    
    var typographicBounds: TypographicBounds {
        var _ascent: CGFloat = 0
        var _descent: CGFloat = 0
        var _leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(self, &_ascent, &_descent, &_leading)
        return .init(width: width, ascent: _ascent, descent: _descent, leading: _leading)
    }
    
    var bounds: CGRect {
        return CTLineGetBoundsWithOptions(self, [])
    }
}

