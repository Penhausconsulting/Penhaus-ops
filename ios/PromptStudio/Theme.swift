//
//  Theme.swift
//  PromptStudio
//

import SwiftUI

enum Theme {
    // Editorial cream / aubergine palette
    static let paper = Color(red: 0.961, green: 0.937, blue: 0.890)         // #F5EFE3
    static let paperDeep = Color(red: 0.929, green: 0.898, blue: 0.835)     // slightly darker cream
    static let ink = Color(red: 0.110, green: 0.094, blue: 0.082)           // near-black ink
    static let inkSoft = Color(red: 0.290, green: 0.247, blue: 0.227)       // warm gray ink
    static let inkFaint = Color(red: 0.498, green: 0.451, blue: 0.420)      // warm muted
    static let burgundy = Color(red: 0.361, green: 0.102, blue: 0.180)      // #5C1A2E
    static let burgundyDeep = Color(red: 0.165, green: 0.090, blue: 0.133)  // #2A1722
    static let accent = Color(red: 0.812, green: 0.349, blue: 0.412)        // pink rose accent
    static let rule = Color(red: 0.110, green: 0.094, blue: 0.082).opacity(0.18)
}

extension Font {
    static func serifTitle(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
    static func serifBody(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }
    static func monoLabel(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }
}
