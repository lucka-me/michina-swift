//
//  RapidCharacterRecognition+Sidecar.swift
//  Magearna
//
//  Created by Lucka on 2026-05-31.
//

import Foundation
import SwiftProtobuf

extension RapidCharacterRecognition {
    struct Sidecar : Sendable {
        let characters: [ String ]
        
        init(model: InferenceModel, cacheDirectory: URL) throws {
            let characterSetURL = model
                .directoryURL(in: cacheDirectory)
                .appending(component: "charset")
                .appendingPathExtension("txt")
            
            let characterSet: String
            if FileManager.default.fileExists(at: characterSetURL) {
                // In Python, String.splitlines() will trim the ending empty line
                characterSet = try .init(contentsOf: characterSetURL, encoding: .utf8)
                    .trimmingCharacters(in: .newlines)
            } else {
                let modelData = try ONNXPartialModel(
                    serializedBytes: Data(contentsOf: model.modelFileURL(in: cacheDirectory)),
                    options: .discardUnknownFields(true)
                )
                
                guard
                    let characterProperty = modelData.metadataProps
                        .first(where: { $0.key == "character" })
                else {
                    fatalError("No characters metadata property presents in the model.")
                }
                characterSet = characterProperty.value
            }
            
            self.characters = [ "" ]
                + characterSet.components(separatedBy: .newlines)
                + [ " " ]
        }
    }
}
