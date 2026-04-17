//
//  SignatureImage.swift
//
//  Renders a list of stroke paths to a transparent PNG so we can persist
//  signatures on invoices / maintenance agreements.
//

import UIKit
import SwiftUI

enum SignatureImage {
    /// Returns PNG data for the given strokes rendered on a transparent canvas.
    static func render(strokes: [[CGPoint]], size: CGSize, lineWidth: CGFloat = 2) -> Data? {
        guard !strokes.isEmpty else { return nil }
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            let c = ctx.cgContext
            c.setLineCap(.round)
            c.setLineJoin(.round)
            c.setLineWidth(lineWidth)
            c.setStrokeColor(UIColor.label.cgColor)
            for stroke in strokes {
                guard stroke.count > 1 else { continue }
                c.beginPath()
                c.move(to: stroke[0])
                for p in stroke.dropFirst() { c.addLine(to: p) }
                c.strokePath()
            }
        }
        return img.pngData()
    }

    static func base64(strokes: [[CGPoint]], size: CGSize) -> String? {
        render(strokes: strokes, size: size)?.base64EncodedString()
    }
}
