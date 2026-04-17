//
//  Job+Transferable.swift
//
//  Lets SwiftUI's drag-and-drop machinery carry a Job between
//  dispatch-board columns. Encodes as JSON UTType so it works with
//  both intra-app drops and (future) cross-app sharing.
//

import SwiftUI
import UniformTypeIdentifiers

extension Job: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .hvacJob)
    }
}

extension UTType {
    static let hvacJob = UTType(exportedAs: "com.cowboysac.hvacfieldops.job")
}
