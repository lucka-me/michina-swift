//
//  ArcFace+Sidecar.swift
//  Magearna
//
//  Created by Lucka on 2026-06-10.
//

import CoreImage
import Foundation
import SwiftProtobuf

extension ArcFace {
    struct Sidecar : Sendable {
        let supportsBatch: Bool
        let gamma: CGImage.Gamma
        
        init(
            model: InferenceModel,
            cacheDirectory: URL,
            isCoreMLExecutionProviderEnabled: Bool
        ) throws {
            switch model.revision! {
            case .legacy:
                // Invalid shape for output feature '_513'. (Underlying error: MultiArray shape
                // (2 x 64 x 7 x 7) does not match the shape (1 x 64 x 7 x 7) specified in the model
                // description)
                supportsBatch = !(
                    model.suiteName == "buffalo_s" &&
                    isCoreMLExecutionProviderEnabled
                )
                
                let modelData = try ONNXPartialModel(
                    serializedBytes: Data(contentsOf: model.modelFileURL(in: cacheDirectory)),
                    options: .discardUnknownFields(true)
                )
                
                var subAndMul = (sub: false, mul: false)
                for node in modelData.graph.node.prefix(8) where !subAndMul.mul || !subAndMul.sub {
                    if node.name.starts(with: "Sub") || node.name.starts(with: "_minus") {
                        subAndMul.sub = true
                    } else if node.name.starts(with: "Mul") || node.name.starts(with: "_mul") {
                        subAndMul.mul = true
                    }
                }
                self.gamma = if subAndMul.sub, subAndMul.mul {
                    .range(0 ... 255)
                } else {
                    .range(-1 ... 1)
                }
            case .revision2:
                supportsBatch = true
                gamma = .identity
            }
        }
    }
}
