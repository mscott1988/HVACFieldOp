//
//  CameraPreview.swift
//
//  Hosts the AVCaptureVideoPreviewLayer inside a SwiftUI view.
//

import SwiftUI
import AVFoundation

struct CameraPreview: UIViewRepresentable {
    let previewLayer: AVCaptureVideoPreviewLayer?

    func makeUIView(context: Context) -> PreviewView {
        PreviewView(frame: .zero)
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        if let layer = previewLayer, uiView.layer.sublayers?.contains(layer) != true {
            uiView.layer.sublayers?.removeAll(where: { $0 is AVCaptureVideoPreviewLayer })
            uiView.previewLayer = layer
            uiView.setNeedsLayout()
        }
    }

    final class PreviewView: UIView {
        var previewLayer: AVCaptureVideoPreviewLayer? {
            didSet {
                oldValue?.removeFromSuperlayer()
                if let l = previewLayer { layer.addSublayer(l) }
                setNeedsLayout()
            }
        }
        override func layoutSubviews() {
            super.layoutSubviews()
            previewLayer?.frame = bounds
        }
    }
}
