//
//  CameraController.swift
//
//  Thin wrapper around AVFoundation for a live preview + still capture.
//  Keeps SwiftUI out of AVFoundation's queue discipline.
//

import AVFoundation
import UIKit
import CoreLocation

@MainActor
final class CameraController: NSObject, ObservableObject {
    @Published var isAuthorized = false
    @Published var previewLayer: AVCaptureVideoPreviewLayer?
    @Published var lastImage: UIImage?

    private let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "hvac.camera.queue")
    private var captureCompletion: ((UIImage?) -> Void)?

    // MARK: lifecycle

    func start() async {
        await ensureAuthorization()
        guard isAuthorized else { return }
        queue.async { [weak self] in
            self?.configureIfNeeded()
            if !(self?.session.isRunning ?? false) { self?.session.startRunning() }
        }
    }

    func stop() {
        queue.async { [weak self] in
            self?.session.stopRunning()
        }
    }

    private func ensureAuthorization() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:  isAuthorized = true
        case .notDetermined:
            isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
        default:
            isAuthorized = false
        }
    }

    private func configureIfNeeded() {
        guard session.inputs.isEmpty else { return }
        session.beginConfiguration()
        session.sessionPreset = .photo

        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
        }

        if session.canAddOutput(output) { session.addOutput(output) }
        session.commitConfiguration()

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        DispatchQueue.main.async { self.previewLayer = layer }
    }

    // MARK: capture

    func capture(completion: @escaping (UIImage?) -> Void) {
        captureCompletion = completion
        let settings = AVCapturePhotoSettings()
        settings.flashMode = .auto
        output.capturePhoto(with: settings, delegate: self)
    }
}

extension CameraController: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput,
                                 didFinishProcessingPhoto photo: AVCapturePhoto,
                                 error: Error?) {
        let image: UIImage? = {
            guard error == nil, let data = photo.fileDataRepresentation() else { return nil }
            return UIImage(data: data)
        }()
        Task { @MainActor in
            self.lastImage = image
            self.captureCompletion?(image)
            self.captureCompletion = nil
        }
    }
}
