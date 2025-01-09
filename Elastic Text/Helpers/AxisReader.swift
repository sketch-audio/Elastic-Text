//
//  AxisReaderr.swift
//  Elastic Text
//
//  Created by Ryan Robinson on 1/9/25.
//

import SwiftUI

extension View {
    func readingAxis(_ axis: AxisReader<Self>.Axis, with value: Binding<CGFloat>) -> some View {
        AxisReader(axis: axis, value: value, content: self)
    }
}

struct AxisReader<Content: View>: View {
    //
    enum Axis { case width, height }
    
    var axis: Axis
    var value: Binding<CGFloat>
    let content: Content
    
    var body: some View {
        content
            .background {
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: AxisSizeKey.self, value: axis == .width ? proxy.size.width : proxy.size.height)
                }
            }
            .onPreferenceChange(AxisSizeKey.self) { value.wrappedValue = $0 }
    }
}

struct AxisSizeKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value += nextValue()
    }
}
