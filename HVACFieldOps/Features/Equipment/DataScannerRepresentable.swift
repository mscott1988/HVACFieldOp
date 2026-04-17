//
//  DataScannerRepresentable.swift
//
//  SwiftUI wrapper around VisionKit's DataScannerViewController.
//  iOS 16+, needs a device with Neural Engine. Fails gracefully in
//  simulator (the scanner view's `isSupported` returns false there).
//

import SwiftUI
import VisionKit

@available(iOS 16.0, *)
struct DataScannerRepresentable: UIViewControllerRepresentable {

    @Binding var recognizedStrings: [String]
    var onDismiss: () -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(
            recognizedDataTypes: [.text()],
            qualityLevel: .accurate,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: true,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        vc.delegate = context.coordinator
        try? vc.startScanning()
        return vc
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let parent: DataScannerRepresentable
        private var rollingTexts: Set<String> = []

        init(_ parent: DataScannerRepresentable) { self.parent = parent }

        func dataScanner(_ scanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            accumulate(allItems)
        }

        func dataScanner(_ scanner: DataScannerViewController,
                         didUpdate updatedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            accumulate(allItems)
        }

        private func accumulate(_ items: [RecognizedItem]) {
            for item in items {
                if case .text(let txt) = item {
                    rollingTexts.insert(txt.transcript)
                }
            }
            parent.recognizedStrings = Array(rollingTexts)
        }
    }
}
