//
//  PhotoCaptureView.swift
//
//  Real camera-backed photo capture for the before/during/after stages.
//  Captured image is written to the app's Documents directory and a
//  JobPhoto record is saved via the API. GPS stamp is included when
//  location permission is granted.
//

import SwiftUI
import AVFoundation
import CoreLocation

struct PhotoCaptureView: View {
    let job: Job

    @EnvironmentObject var session: SessionStore
    @Environment(\.dismiss) private var dismiss

    @StateObject private var camera = CameraController()
    @StateObject private var location = LocationOnce()

    @State private var stage: JobPhoto.Stage = .before
    @State private var captured: UIImage?
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Stage", selection: $stage) {
                    ForEach(JobPhoto.Stage.allCases, id: \.self) { s in
                        Text(s.rawValue.capitalized).tag(s)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                ZStack {
                    RoundedRectangle(cornerRadius: Theme.radiusLg).fill(Color.black)
                    if let img = captured {
                        Image(uiImage: img).resizable().scaledToFill()
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusLg))
                    } else if camera.isAuthorized, let layer = camera.previewLayer {
                        CameraPreview(previewLayer: layer)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusLg))
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "camera.metering.unknown")
                                .font(.system(size: 40)).foregroundStyle(.white.opacity(0.7))
                            Text(camera.isAuthorized ? "Loading camera…" : "Camera permission needed")
                                .foregroundStyle(.white.opacity(0.8)).font(.subheadline)
                        }
                    }
                }
                .frame(height: 420)
                .padding(.horizontal)

                HStack(spacing: 10) {
                    if captured != nil {
                        Button("Retake") { captured = nil }.secondaryButtonStyle()
                        Button {
                            Task { await save() }
                        } label: {
                            if isSaving { ProgressView().tint(.white) }
                            else { Text("Save \(stage.rawValue) photo") }
                        }
                        .primaryButtonStyle()
                        .disabled(isSaving)
                    } else {
                        Button { capture() } label: {
                            Label("Capture", systemImage: "camera.fill")
                        }
                        .primaryButtonStyle()
                        .disabled(!camera.isAuthorized || camera.previewLayer == nil)
                    }
                }
                .padding()

                Spacer(minLength: 0)
            }
            .navigationTitle("Photo · Job #\(job.number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .task {
                await camera.start()
                location.requestOnce()
            }
            .onDisappear { camera.stop() }
        }
    }

    private func capture() {
        camera.capture { img in
            self.captured = img
        }
    }

    private func save() async {
        guard let img = captured,
              let jpeg = img.jpegData(compressionQuality: 0.82) else { return }
        isSaving = true
        defer { isSaving = false }

        let filename = "job-\(job.number)-\(stage.rawValue)-\(Int(Date().timeIntervalSince1970)).jpg"
        let fileURL = PhotoStore.documentsURL.appendingPathComponent(filename)
        try? jpeg.write(to: fileURL)

        let photo = JobPhoto(
            id: UUID(), jobID: job.id, stage: stage, capturedAt: Date(),
            lat: location.coordinate?.latitude,
            lng: location.coordinate?.longitude,
            filename: filename
        )
        do {
            try await session.api.savePhoto(photo, data: jpeg)
            await session.refresh()
            dismiss()
        } catch {
            session.errorMessage = error.localizedDescription
        }
    }
}

// MARK: - PhotoStore helper

enum PhotoStore {
    static var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    static func image(for photo: JobPhoto) -> UIImage? {
        let url = documentsURL.appendingPathComponent(photo.filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}

// MARK: - Tiny location grabber

@MainActor
final class LocationOnce: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var coordinate: CLLocationCoordinate2D?
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestOnce() {
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
        default: break
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse ||
           manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager,
                                     didUpdateLocations locations: [CLLocation]) {
        guard let c = locations.first?.coordinate else { return }
        Task { @MainActor in self.coordinate = c }
    }

    nonisolated func locationManager(_ manager: CLLocationManager,
                                     didFailWithError error: Error) { /* ignore for demo */ }
}
