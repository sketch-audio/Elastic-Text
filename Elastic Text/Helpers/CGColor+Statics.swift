//
//  CGColor+Statics.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 2/3/25.
//

import CoreGraphics

extension CGColor {
    static var black: CGColor { CGColor(gray: 0, alpha: 1) }
    static var white: CGColor { CGColor(gray: 1, alpha: 1) }
    static var red: CGColor { CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1) }
    static var green: CGColor { CGColor(srgbRed: 0, green: 1, blue: 0, alpha: 1) }
    static var blue: CGColor { CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1) }
    static var clear: CGColor { CGColor(gray: 0, alpha: 0) }
}
